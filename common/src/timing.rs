//! Spec §7: 10 warm-ups, 100 event-timed launches, median + IQR, noisy flag.

use std::sync::Arc;

use cuda_core::{CudaContext, CudaStream, DriverError};

pub const WARMUP: usize = 10;
pub const SAMPLES: usize = 100;

#[derive(Debug, Clone, PartialEq)]
pub struct Timing {
    pub median_us: f64,
    pub iqr_us: f64,
    pub noisy: bool,
    pub samples: usize,
}

/// Linear-interpolated quantile on sorted data (R type 7 / numpy default).
fn quantile(sorted: &[f64], q: f64) -> f64 {
    let n = sorted.len();
    assert!(n > 0);
    let pos = q * (n - 1) as f64;
    let lo = pos.floor() as usize;
    let hi = pos.ceil() as usize;
    let frac = pos - lo as f64;
    sorted[lo] + (sorted[hi] - sorted[lo]) * frac
}

pub fn summarize(samples_us: &[f64]) -> Timing {
    let mut s = samples_us.to_vec();
    s.sort_by(|a, b| a.partial_cmp(b).expect("NaN sample"));
    let median_us = quantile(&s, 0.5);
    let iqr_us = quantile(&s, 0.75) - quantile(&s, 0.25);
    Timing {
        median_us,
        iqr_us,
        noisy: iqr_us > 0.05 * median_us,
        samples: s.len(),
    }
}

/// Runs `launch` WARMUP times untimed, then SAMPLES times with an event pair
/// around each launch, and summarizes the per-launch device times.
///
/// Generic over the launch's error type because the typed `#[cuda_module]`
/// launch and the raw driver launch return different error types.
pub fn time_launches<E: std::fmt::Debug>(
    ctx: &Arc<CudaContext>,
    stream: &Arc<CudaStream>,
    mut launch: impl FnMut() -> Result<(), E>,
) -> Result<Timing, String> {
    let drv = |e: DriverError| format!("{e:?}");
    for _ in 0..WARMUP {
        launch().map_err(|e| format!("warm-up launch: {e:?}"))?;
    }
    stream.synchronize().map_err(drv)?;
    let mut samples = Vec::with_capacity(SAMPLES);
    for _ in 0..SAMPLES {
        let start = ctx.new_event().map_err(drv)?;
        let end = ctx.new_event().map_err(drv)?;
        start.record(stream).map_err(drv)?;
        launch().map_err(|e| format!("timed launch: {e:?}"))?;
        end.record(stream).map_err(drv)?;
        samples.push(start.elapsed_ms(&end).map_err(drv)? as f64 * 1000.0);
    }
    Ok(summarize(&samples))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn summarize_odd_count() {
        let t = summarize(&[5.0, 1.0, 3.0]);
        assert_eq!(t.median_us, 3.0);
        assert_eq!(t.iqr_us, 2.0); // q25 = 2.0, q75 = 4.0
        assert!(t.noisy);
        assert_eq!(t.samples, 3);
    }

    #[test]
    fn summarize_even_count_interpolates_median() {
        let t = summarize(&[1.0, 2.0, 3.0, 4.0]);
        assert_eq!(t.median_us, 2.5);
    }

    #[test]
    fn summarize_flags_noisy_at_five_percent() {
        // 100 samples at 100.0 with IQR exactly 0 -> not noisy.
        let quiet = vec![100.0; 100];
        assert!(!summarize(&quiet).noisy);
        // 100 samples spread linearly over [90, 110]: median = 100, q25 ≈ 94.95,
        // q75 ≈ 104.85, IQR ≈ 9.9 > 5.0 = 5 % of the median.
        let spread: Vec<f64> = (0..100).map(|i| 90.0 + 20.0 * (i as f64) / 99.0).collect();
        assert!(summarize(&spread).noisy);
        // Same shape over [99, 101]: IQR ≈ 0.99 < 5.0.
        let tight: Vec<f64> = (0..100).map(|i| 99.0 + 2.0 * (i as f64) / 99.0).collect();
        assert!(!summarize(&tight).noisy);
    }
}
