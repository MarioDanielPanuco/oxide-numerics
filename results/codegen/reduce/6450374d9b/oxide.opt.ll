; ModuleID = 'reduce.linked.ll'
source_filename = "llvm-link"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"

@__shared_mem_4a6d4e0ebd8eb8ec_a0778b09e3169667 = local_unnamed_addr addrspace(3) global [8 x float] zeroinitializer, align 4
@__shared_mem_4a6d4e0ebd8eb8ec_b4fe92e051dbfa08 = local_unnamed_addr addrspace(3) global [8 x double] zeroinitializer, align 8
@llvm.used = appending global [10 x ptr] [ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treedEB4_, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treefEB4_, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treedEB4_, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treefEB4_, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb0_EB4_, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb0_EB4_, ptr @copy_TID_6bc8b1ae90f394206fd5d246d8f6f54f, ptr @copy_TID_f400e0671c254a85fea60f8f618b7ca9, ptr @dot_atomic_f32, ptr @dot_atomic_f64], section "llvm.metadata"

; Function Attrs: convergent nounwind
define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treedEB4_(double %v0) #0 {
entry:
  %v4.i = bitcast double %v0 to i64
  %v5.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i, i32 16, i32 -1) #11
  %v6.i = bitcast i64 %v5.i to double
  %v4.i13 = fadd contract double %v0, %v6.i
  %v4.i1 = bitcast double %v4.i13 to i64
  %v5.i2 = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i1, i32 8, i32 -1) #11
  %v6.i3 = bitcast i64 %v5.i2 to double
  %v4.i14 = fadd contract double %v4.i13, %v6.i3
  %v4.i4 = bitcast double %v4.i14 to i64
  %v5.i5 = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i4, i32 4, i32 -1) #11
  %v6.i6 = bitcast i64 %v5.i5 to double
  %v4.i15 = fadd contract double %v4.i14, %v6.i6
  %v4.i7 = bitcast double %v4.i15 to i64
  %v5.i8 = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i7, i32 2, i32 -1) #11
  %v6.i9 = bitcast i64 %v5.i8 to double
  %v4.i16 = fadd contract double %v4.i15, %v6.i9
  %v4.i10 = bitcast double %v4.i16 to i64
  %v5.i11 = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i10, i32 1, i32 -1) #11
  %v6.i12 = bitcast i64 %v5.i11 to double
  %v4.i17 = fadd contract double %v4.i16, %v6.i12
  ret double %v4.i17
}

; Function Attrs: convergent norecurse nounwind memory(inaccessiblemem: readwrite)
define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treefEB4_(float %v0) #1 {
entry:
  %v4.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v0, i32 16, i32 31) #12
  %v4.i5 = fadd contract float %v0, %v4.i
  %v4.i1 = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i5, i32 8, i32 31) #12
  %v4.i6 = fadd contract float %v4.i5, %v4.i1
  %v4.i2 = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i6, i32 4, i32 31) #12
  %v4.i7 = fadd contract float %v4.i6, %v4.i2
  %v4.i3 = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i7, i32 2, i32 31) #12
  %v4.i8 = fadd contract float %v4.i7, %v4.i3
  %v4.i4 = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i8, i32 1, i32 31) #12
  %v4.i9 = fadd contract float %v4.i8, %v4.i4
  ret float %v4.i9
}

; Function Attrs: convergent nounwind
define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treedEB4_(double %v0, ptr addrspace(3) nofree captures(none) %v1) #0 {
entry:
  %v4 = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v5 = and i32 %v4, 31
  %v7 = lshr i32 %v4, 5
  %v4.i.i = bitcast double %v0 to i64
  %v5.i.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i.i, i32 16, i32 -1) #11
  %v6.i.i = bitcast i64 %v5.i.i to double
  %v4.i13.i = fadd contract double %v0, %v6.i.i
  %v4.i1.i = bitcast double %v4.i13.i to i64
  %v5.i2.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i1.i, i32 8, i32 -1) #11
  %v6.i3.i = bitcast i64 %v5.i2.i to double
  %v4.i14.i = fadd contract double %v4.i13.i, %v6.i3.i
  %v4.i4.i = bitcast double %v4.i14.i to i64
  %v5.i5.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i4.i, i32 4, i32 -1) #11
  %v6.i6.i = bitcast i64 %v5.i5.i to double
  %v4.i15.i = fadd contract double %v4.i14.i, %v6.i6.i
  %v4.i7.i = bitcast double %v4.i15.i to i64
  %v5.i8.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i7.i, i32 2, i32 -1) #11
  %v6.i9.i = bitcast i64 %v5.i8.i to double
  %v4.i16.i = fadd contract double %v4.i15.i, %v6.i9.i
  %v4.i10.i = bitcast double %v4.i16.i to i64
  %v5.i11.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i10.i, i32 1, i32 -1) #11
  %v27 = addrspacecast ptr addrspace(3) %v1 to ptr
  %v9 = icmp eq i32 %v5, 0
  br i1 %v9, label %bb3, label %bb4

bb3:                                              ; preds = %entry
  %v10 = zext nneg i32 %v7 to i64
  %v11 = getelementptr inbounds nuw [8 x i8], ptr %v27, i64 %v10
  %v6.i12.i = bitcast i64 %v5.i11.i to double
  %v4.i17.i = fadd contract double %v4.i16.i, %v6.i12.i
  store double %v4.i17.i, ptr %v11, align 8
  br label %bb4

bb4:                                              ; preds = %bb3, %entry
  tail call void @llvm.nvvm.barrier.cta.sync.aligned.all(i32 0) #12
  %v13 = icmp eq i32 %v7, 0
  br i1 %v13, label %bb6, label %bb17

bb6:                                              ; preds = %bb4
  %v14 = icmp samesign ugt i32 %v5, 7
  br i1 %v14, label %bb9, label %bb7

bb7:                                              ; preds = %bb6
  %v16 = zext nneg i32 %v5 to i64
  %v17 = getelementptr inbounds nuw [8 x i8], ptr %v27, i64 %v16
  %v18 = load double, ptr %v17, align 8
  br label %bb9

bb9:                                              ; preds = %bb6, %bb7
  %v19 = phi double [ %v18, %bb7 ], [ 0.000000e+00, %bb6 ]
  %v4.i = bitcast double %v19 to i64
  %v5.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i, i32 4, i32 -1) #11
  %v6.i = bitcast i64 %v5.i to double
  %v4.i7 = fadd contract double %v19, %v6.i
  %v4.i1 = bitcast double %v4.i7 to i64
  %v5.i2 = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i1, i32 2, i32 -1) #11
  %v6.i3 = bitcast i64 %v5.i2 to double
  %v4.i8 = fadd contract double %v4.i7, %v6.i3
  %v4.i4 = bitcast double %v4.i8 to i64
  %v5.i5 = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i4, i32 1, i32 -1) #11
  %v6.i6 = bitcast i64 %v5.i5 to double
  %v4.i9 = fadd contract double %v4.i8, %v6.i6
  br label %bb17

bb17:                                             ; preds = %bb4, %bb9
  %v26 = phi double [ %v4.i9, %bb9 ], [ 0.000000e+00, %bb4 ]
  ret double %v26
}

; Function Attrs: convergent norecurse nounwind
define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treefEB4_(float %v0, ptr addrspace(3) nofree captures(none) %v1) #2 {
entry:
  %v4 = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v5 = and i32 %v4, 31
  %v7 = lshr i32 %v4, 5
  %v4.i.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v0, i32 16, i32 31) #12
  %v4.i5.i = fadd contract float %v0, %v4.i.i
  %v4.i1.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i5.i, i32 8, i32 31) #12
  %v4.i6.i = fadd contract float %v4.i5.i, %v4.i1.i
  %v4.i2.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i6.i, i32 4, i32 31) #12
  %v4.i7.i = fadd contract float %v4.i6.i, %v4.i2.i
  %v4.i3.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i7.i, i32 2, i32 31) #12
  %v4.i8.i = fadd contract float %v4.i7.i, %v4.i3.i
  %v4.i4.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i8.i, i32 1, i32 31) #12
  %v27 = addrspacecast ptr addrspace(3) %v1 to ptr
  %v9 = icmp eq i32 %v5, 0
  br i1 %v9, label %bb3, label %bb4

bb3:                                              ; preds = %entry
  %v10 = zext nneg i32 %v7 to i64
  %v11 = getelementptr inbounds nuw [4 x i8], ptr %v27, i64 %v10
  %v4.i9.i = fadd contract float %v4.i8.i, %v4.i4.i
  store float %v4.i9.i, ptr %v11, align 4
  br label %bb4

bb4:                                              ; preds = %bb3, %entry
  tail call void @llvm.nvvm.barrier.cta.sync.aligned.all(i32 0) #12
  %v13 = icmp eq i32 %v7, 0
  br i1 %v13, label %bb6, label %bb17

bb6:                                              ; preds = %bb4
  %v14 = icmp samesign ugt i32 %v5, 7
  br i1 %v14, label %bb9, label %bb7

bb7:                                              ; preds = %bb6
  %v16 = zext nneg i32 %v5 to i64
  %v17 = getelementptr inbounds nuw [4 x i8], ptr %v27, i64 %v16
  %v18 = load float, ptr %v17, align 4
  br label %bb9

bb9:                                              ; preds = %bb6, %bb7
  %v19 = phi float [ %v18, %bb7 ], [ 0.000000e+00, %bb6 ]
  %v4.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v19, i32 4, i32 31) #12
  %v4.i3 = fadd contract float %v19, %v4.i
  %v4.i1 = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i3, i32 2, i32 31) #12
  %v4.i4 = fadd contract float %v4.i3, %v4.i1
  %v4.i2 = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i4, i32 1, i32 31) #12
  %v4.i5 = fadd contract float %v4.i4, %v4.i2
  br label %bb17

bb17:                                             ; preds = %bb4, %bb9
  %v26 = phi float [ %v4.i5, %bb9 ], [ 0.000000e+00, %bb4 ]
  ret float %v26
}

; Function Attrs: convergent nounwind memory(argmem: read, inaccessiblemem: write)
define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb0_EB4_(ptr nofree readonly captures(none) %v0, i64 %v1, ptr nofree readonly captures(none) %v2, i64 %v3, i32 %v4) #3 {
entry:
  %v13 = zext i32 %v4 to i64
  %v14 = shl nuw nsw i64 %v13, 3
  %v15 = add nuw nsw i64 %v14, 8
  %v16.not = icmp ugt i64 %v15, %v1
  br i1 %v16.not, label %bb13.preheader, label %bb25.preheader

bb25.preheader:                                   ; preds = %entry
  %0 = sub nuw i64 %v1, %v14
  %1 = tail call i64 @llvm.usub.sat.i64(i64 %v3, i64 %v14)
  %.fr = freeze i64 %1
  %umin = tail call i64 @llvm.umin.i64(i64 %.fr, i64 %0)
  %umin15 = tail call i64 @llvm.umin.i64(i64 %umin, i64 7)
  %.not = icmp eq i64 %0, %umin15
  br i1 %.not, label %bb26, label %bb25.preheader.split

bb25.preheader.split:                             ; preds = %bb25.preheader
  %.not18 = icmp eq i64 %.fr, %umin15
  br i1 %.not18, label %bb27, label %bb25.preheader.split.split

bb25.preheader.split.split:                       ; preds = %bb25.preheader.split
  %v26 = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v14
  %v27 = load double, ptr %v26, align 8
  %v31 = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v14
  %v32 = load double, ptr %v31, align 8
  %2 = tail call double @llvm.fma.f64(double %v27, double %v32, double 0.000000e+00)
  %v23.1 = or disjoint i64 %v14, 1
  %v26.1 = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v23.1
  %v27.1 = load double, ptr %v26.1, align 8
  %v31.1 = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v23.1
  %v32.1 = load double, ptr %v31.1, align 8
  %3 = tail call double @llvm.fma.f64(double %v27.1, double %v32.1, double %2)
  %v23.2 = or disjoint i64 %v14, 2
  %v26.2 = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v23.2
  %v27.2 = load double, ptr %v26.2, align 8
  %v31.2 = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v23.2
  %v32.2 = load double, ptr %v31.2, align 8
  %4 = tail call double @llvm.fma.f64(double %v27.2, double %v32.2, double %3)
  %v23.3 = or disjoint i64 %v14, 3
  %v26.3 = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v23.3
  %v27.3 = load double, ptr %v26.3, align 8
  %v31.3 = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v23.3
  %v32.3 = load double, ptr %v31.3, align 8
  %5 = tail call double @llvm.fma.f64(double %v27.3, double %v32.3, double %4)
  %v23.4 = or disjoint i64 %v14, 4
  %v26.4 = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v23.4
  %v27.4 = load double, ptr %v26.4, align 8
  %v31.4 = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v23.4
  %v32.4 = load double, ptr %v31.4, align 8
  %6 = tail call double @llvm.fma.f64(double %v27.4, double %v32.4, double %5)
  %v23.5 = or disjoint i64 %v14, 5
  %v26.5 = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v23.5
  %v27.5 = load double, ptr %v26.5, align 8
  %v31.5 = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v23.5
  %v32.5 = load double, ptr %v31.5, align 8
  %7 = tail call double @llvm.fma.f64(double %v27.5, double %v32.5, double %6)
  %v23.6 = or disjoint i64 %v14, 6
  %v26.6 = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v23.6
  %v27.6 = load double, ptr %v26.6, align 8
  %v31.6 = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v23.6
  %v32.6 = load double, ptr %v31.6, align 8
  %8 = tail call double @llvm.fma.f64(double %v27.6, double %v32.6, double %7)
  %v23.7 = or disjoint i64 %v14, 7
  %v26.7 = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v23.7
  %v27.7 = load double, ptr %v26.7, align 8
  %v31.7 = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v23.7
  %v32.7 = load double, ptr %v31.7, align 8
  %9 = tail call double @llvm.fma.f64(double %v27.7, double %v32.7, double %8)
  br label %bb21

bb13.preheader:                                   ; preds = %entry
  %v36.not9 = icmp samesign ult i64 %v14, %v1
  br i1 %v36.not9, label %bb16.preheader, label %bb21

bb16.preheader:                                   ; preds = %bb13.preheader
  %10 = tail call i64 @llvm.usub.sat.i64(i64 %v3, i64 %v14)
  %11 = xor i64 %v14, -1
  %12 = add nsw i64 %v1, %11
  %.not19.not = icmp ugt i64 %10, %12
  br i1 %.not19.not, label %bb16.preheader21, label %bb29

bb16.preheader21:                                 ; preds = %bb16.preheader
  %xtraiter = and i64 %v1, 3
  %lcmp.mod.not = icmp eq i64 %xtraiter, 0
  br i1 %lcmp.mod.not, label %bb16.prol.loopexit, label %bb16.prol

bb16.prol:                                        ; preds = %bb16.preheader21, %bb16.prol
  %v3511.prol = phi i64 [ %v48.prol, %bb16.prol ], [ %v14, %bb16.preheader21 ]
  %v3410.prol = phi double [ %13, %bb16.prol ], [ 0.000000e+00, %bb16.preheader21 ]
  %prol.iter = phi i64 [ %prol.iter.next, %bb16.prol ], [ 0, %bb16.preheader21 ]
  %v40.prol = getelementptr inbounds [8 x i8], ptr %v0, i64 %v3511.prol
  %v41.prol = load double, ptr %v40.prol, align 8
  %v45.prol = getelementptr inbounds [8 x i8], ptr %v2, i64 %v3511.prol
  %v46.prol = load double, ptr %v45.prol, align 8
  %13 = tail call double @llvm.fma.f64(double %v41.prol, double %v46.prol, double %v3410.prol)
  %v48.prol = add i64 %v3511.prol, 1
  %prol.iter.next = add i64 %prol.iter, 1
  %prol.iter.cmp.not = icmp eq i64 %prol.iter.next, %xtraiter
  br i1 %prol.iter.cmp.not, label %bb16.prol.loopexit, label %bb16.prol, !llvm.loop !2

bb16.prol.loopexit:                               ; preds = %bb16.prol, %bb16.preheader21
  %.lcssa.unr = phi double [ poison, %bb16.preheader21 ], [ %13, %bb16.prol ]
  %v3511.unr = phi i64 [ %v14, %bb16.preheader21 ], [ %v48.prol, %bb16.prol ]
  %v3410.unr = phi double [ 0.000000e+00, %bb16.preheader21 ], [ %13, %bb16.prol ]
  %14 = icmp ult i64 %12, 3
  br i1 %14, label %bb21, label %bb16

bb16:                                             ; preds = %bb16.prol.loopexit, %bb16
  %v3511 = phi i64 [ %v48.3, %bb16 ], [ %v3511.unr, %bb16.prol.loopexit ]
  %v3410 = phi double [ %18, %bb16 ], [ %v3410.unr, %bb16.prol.loopexit ]
  %v40 = getelementptr inbounds [8 x i8], ptr %v0, i64 %v3511
  %v41 = load double, ptr %v40, align 8
  %v45 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v3511
  %v46 = load double, ptr %v45, align 8
  %15 = tail call double @llvm.fma.f64(double %v41, double %v46, double %v3410)
  %v48 = add i64 %v3511, 1
  %v40.1 = getelementptr inbounds [8 x i8], ptr %v0, i64 %v48
  %v41.1 = load double, ptr %v40.1, align 8
  %v45.1 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v48
  %v46.1 = load double, ptr %v45.1, align 8
  %16 = tail call double @llvm.fma.f64(double %v41.1, double %v46.1, double %15)
  %v48.1 = add i64 %v3511, 2
  %v40.2 = getelementptr inbounds [8 x i8], ptr %v0, i64 %v48.1
  %v41.2 = load double, ptr %v40.2, align 8
  %v45.2 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v48.1
  %v46.2 = load double, ptr %v45.2, align 8
  %17 = tail call double @llvm.fma.f64(double %v41.2, double %v46.2, double %16)
  %v48.2 = add i64 %v3511, 3
  %v40.3 = getelementptr inbounds [8 x i8], ptr %v0, i64 %v48.2
  %v41.3 = load double, ptr %v40.3, align 8
  %v45.3 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v48.2
  %v46.3 = load double, ptr %v45.3, align 8
  %18 = tail call double @llvm.fma.f64(double %v41.3, double %v46.3, double %17)
  %v48.3 = add i64 %v3511, 4
  %exitcond.not.3 = icmp eq i64 %v48.3, %v1
  br i1 %exitcond.not.3, label %bb21, label %bb16

bb21:                                             ; preds = %bb16.prol.loopexit, %bb16, %bb25.preheader.split.split, %bb13.preheader
  %v49 = phi double [ %9, %bb25.preheader.split.split ], [ 0.000000e+00, %bb13.preheader ], [ %.lcssa.unr, %bb16.prol.loopexit ], [ %18, %bb16 ]
  ret double %v49

bb26:                                             ; preds = %bb25.preheader
  tail call void @llvm.trap() #12
  unreachable

bb27:                                             ; preds = %bb25.preheader.split
  tail call void @llvm.trap() #12
  unreachable

bb29:                                             ; preds = %bb16.preheader
  tail call void @llvm.trap() #12
  unreachable
}

; Function Attrs: convergent nounwind memory(argmem: read, inaccessiblemem: write)
define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb0_EB4_(ptr nofree readonly captures(none) %v0, i64 %v1, ptr nofree readonly captures(none) %v2, i64 %v3, i32 %v4) #3 {
entry:
  %v13 = zext i32 %v4 to i64
  %v14 = shl nuw nsw i64 %v13, 3
  %v15 = add nuw nsw i64 %v14, 8
  %v16.not = icmp ugt i64 %v15, %v1
  br i1 %v16.not, label %bb13.preheader, label %bb25.preheader

bb25.preheader:                                   ; preds = %entry
  %0 = sub nuw i64 %v1, %v14
  %1 = tail call i64 @llvm.usub.sat.i64(i64 %v3, i64 %v14)
  %.fr = freeze i64 %1
  %umin = tail call i64 @llvm.umin.i64(i64 %.fr, i64 %0)
  %umin15 = tail call i64 @llvm.umin.i64(i64 %umin, i64 7)
  %.not = icmp eq i64 %0, %umin15
  br i1 %.not, label %bb26, label %bb25.preheader.split

bb25.preheader.split:                             ; preds = %bb25.preheader
  %.not18 = icmp eq i64 %.fr, %umin15
  br i1 %.not18, label %bb27, label %bb25.preheader.split.split

bb25.preheader.split.split:                       ; preds = %bb25.preheader.split
  %v26 = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v14
  %v27 = load float, ptr %v26, align 4
  %v31 = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v14
  %v32 = load float, ptr %v31, align 4
  %2 = tail call float @llvm.fma.f32(float %v27, float %v32, float 0.000000e+00)
  %v23.1 = or disjoint i64 %v14, 1
  %v26.1 = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v23.1
  %v27.1 = load float, ptr %v26.1, align 4
  %v31.1 = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v23.1
  %v32.1 = load float, ptr %v31.1, align 4
  %3 = tail call float @llvm.fma.f32(float %v27.1, float %v32.1, float %2)
  %v23.2 = or disjoint i64 %v14, 2
  %v26.2 = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v23.2
  %v27.2 = load float, ptr %v26.2, align 4
  %v31.2 = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v23.2
  %v32.2 = load float, ptr %v31.2, align 4
  %4 = tail call float @llvm.fma.f32(float %v27.2, float %v32.2, float %3)
  %v23.3 = or disjoint i64 %v14, 3
  %v26.3 = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v23.3
  %v27.3 = load float, ptr %v26.3, align 4
  %v31.3 = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v23.3
  %v32.3 = load float, ptr %v31.3, align 4
  %5 = tail call float @llvm.fma.f32(float %v27.3, float %v32.3, float %4)
  %v23.4 = or disjoint i64 %v14, 4
  %v26.4 = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v23.4
  %v27.4 = load float, ptr %v26.4, align 4
  %v31.4 = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v23.4
  %v32.4 = load float, ptr %v31.4, align 4
  %6 = tail call float @llvm.fma.f32(float %v27.4, float %v32.4, float %5)
  %v23.5 = or disjoint i64 %v14, 5
  %v26.5 = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v23.5
  %v27.5 = load float, ptr %v26.5, align 4
  %v31.5 = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v23.5
  %v32.5 = load float, ptr %v31.5, align 4
  %7 = tail call float @llvm.fma.f32(float %v27.5, float %v32.5, float %6)
  %v23.6 = or disjoint i64 %v14, 6
  %v26.6 = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v23.6
  %v27.6 = load float, ptr %v26.6, align 4
  %v31.6 = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v23.6
  %v32.6 = load float, ptr %v31.6, align 4
  %8 = tail call float @llvm.fma.f32(float %v27.6, float %v32.6, float %7)
  %v23.7 = or disjoint i64 %v14, 7
  %v26.7 = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v23.7
  %v27.7 = load float, ptr %v26.7, align 4
  %v31.7 = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v23.7
  %v32.7 = load float, ptr %v31.7, align 4
  %9 = tail call float @llvm.fma.f32(float %v27.7, float %v32.7, float %8)
  br label %bb21

bb13.preheader:                                   ; preds = %entry
  %v36.not9 = icmp samesign ult i64 %v14, %v1
  br i1 %v36.not9, label %bb16.preheader, label %bb21

bb16.preheader:                                   ; preds = %bb13.preheader
  %10 = tail call i64 @llvm.usub.sat.i64(i64 %v3, i64 %v14)
  %11 = xor i64 %v14, -1
  %12 = add nsw i64 %v1, %11
  %.not19.not = icmp ugt i64 %10, %12
  br i1 %.not19.not, label %bb16.preheader21, label %bb29

bb16.preheader21:                                 ; preds = %bb16.preheader
  %xtraiter = and i64 %v1, 3
  %lcmp.mod.not = icmp eq i64 %xtraiter, 0
  br i1 %lcmp.mod.not, label %bb16.prol.loopexit, label %bb16.prol

bb16.prol:                                        ; preds = %bb16.preheader21, %bb16.prol
  %v3511.prol = phi i64 [ %v48.prol, %bb16.prol ], [ %v14, %bb16.preheader21 ]
  %v3410.prol = phi float [ %13, %bb16.prol ], [ 0.000000e+00, %bb16.preheader21 ]
  %prol.iter = phi i64 [ %prol.iter.next, %bb16.prol ], [ 0, %bb16.preheader21 ]
  %v40.prol = getelementptr inbounds [4 x i8], ptr %v0, i64 %v3511.prol
  %v41.prol = load float, ptr %v40.prol, align 4
  %v45.prol = getelementptr inbounds [4 x i8], ptr %v2, i64 %v3511.prol
  %v46.prol = load float, ptr %v45.prol, align 4
  %13 = tail call float @llvm.fma.f32(float %v41.prol, float %v46.prol, float %v3410.prol)
  %v48.prol = add i64 %v3511.prol, 1
  %prol.iter.next = add i64 %prol.iter, 1
  %prol.iter.cmp.not = icmp eq i64 %prol.iter.next, %xtraiter
  br i1 %prol.iter.cmp.not, label %bb16.prol.loopexit, label %bb16.prol, !llvm.loop !4

bb16.prol.loopexit:                               ; preds = %bb16.prol, %bb16.preheader21
  %.lcssa.unr = phi float [ poison, %bb16.preheader21 ], [ %13, %bb16.prol ]
  %v3511.unr = phi i64 [ %v14, %bb16.preheader21 ], [ %v48.prol, %bb16.prol ]
  %v3410.unr = phi float [ 0.000000e+00, %bb16.preheader21 ], [ %13, %bb16.prol ]
  %14 = icmp ult i64 %12, 3
  br i1 %14, label %bb21, label %bb16

bb16:                                             ; preds = %bb16.prol.loopexit, %bb16
  %v3511 = phi i64 [ %v48.3, %bb16 ], [ %v3511.unr, %bb16.prol.loopexit ]
  %v3410 = phi float [ %18, %bb16 ], [ %v3410.unr, %bb16.prol.loopexit ]
  %v40 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v3511
  %v41 = load float, ptr %v40, align 4
  %v45 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v3511
  %v46 = load float, ptr %v45, align 4
  %15 = tail call float @llvm.fma.f32(float %v41, float %v46, float %v3410)
  %v48 = add i64 %v3511, 1
  %v40.1 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v48
  %v41.1 = load float, ptr %v40.1, align 4
  %v45.1 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v48
  %v46.1 = load float, ptr %v45.1, align 4
  %16 = tail call float @llvm.fma.f32(float %v41.1, float %v46.1, float %15)
  %v48.1 = add i64 %v3511, 2
  %v40.2 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v48.1
  %v41.2 = load float, ptr %v40.2, align 4
  %v45.2 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v48.1
  %v46.2 = load float, ptr %v45.2, align 4
  %17 = tail call float @llvm.fma.f32(float %v41.2, float %v46.2, float %16)
  %v48.2 = add i64 %v3511, 3
  %v40.3 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v48.2
  %v41.3 = load float, ptr %v40.3, align 4
  %v45.3 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v48.2
  %v46.3 = load float, ptr %v45.3, align 4
  %18 = tail call float @llvm.fma.f32(float %v41.3, float %v46.3, float %17)
  %v48.3 = add i64 %v3511, 4
  %exitcond.not.3 = icmp eq i64 %v48.3, %v1
  br i1 %exitcond.not.3, label %bb21, label %bb16

bb21:                                             ; preds = %bb16.prol.loopexit, %bb16, %bb25.preheader.split.split, %bb13.preheader
  %v49 = phi float [ %9, %bb25.preheader.split.split ], [ 0.000000e+00, %bb13.preheader ], [ %.lcssa.unr, %bb16.prol.loopexit ], [ %18, %bb16 ]
  ret float %v49

bb26:                                             ; preds = %bb25.preheader
  tail call void @llvm.trap() #12
  unreachable

bb27:                                             ; preds = %bb25.preheader.split
  tail call void @llvm.trap() #12
  unreachable

bb29:                                             ; preds = %bb16.preheader
  tail call void @llvm.trap() #12
  unreachable
}

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @copy_TID_6bc8b1ae90f394206fd5d246d8f6f54f(ptr noalias nofree nonnull readonly align 8 captures(none) %v0, i64 %v1, ptr nofree writeonly captures(address_is_null) %v2, i64 %v3) #4 {
entry:
  %v2.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #12
  %v3.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #12
  %v4.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v9.i.i = zext nneg i32 %v2.i.i to i64
  %v10.i.i = zext nneg i32 %v3.i.i to i64
  %v17.i.i = mul nuw nsw i64 %v9.i.i, %v10.i.i
  %v11.i.i = zext nneg i32 %v4.i.i to i64
  %v18.i.i = add nuw nsw i64 %v17.i.i, %v11.i.i
  %v4.i3.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #12
  %v6.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #12
  %v5.i.i = icmp eq i32 %v4.i3.i, 1
  %v7.i.i = icmp eq i32 %v6.i.i, 1
  %v8.not.not.i.i = and i1 %v5.i.i, %v7.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #12
  %v14.i.i = icmp eq i32 %v13.i.i, 1
  %v15.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #12
  %v16.i.i = icmp eq i32 %v15.i.i, 1
  %v17.i4.i = and i1 %v14.i.i, %v16.i.i
  %.v18.i.i = and i1 %v8.not.not.i.i, %v17.i4.i
  %v22.i.i = select i1 %.v18.i.i, i64 %v18.i.i, i64 -1
  %v23.i = icmp ult i64 %v22.i.i, %v3
  %or.cond1.not.i = select i1 %.v18.i.i, i1 %v23.i, i1 false
  %v26.i = getelementptr inbounds [8 x i8], ptr %v2, i64 %v22.i.i
  %v372.i = icmp ne ptr %v2, null
  %v37.i = select i1 %or.cond1.not.i, i1 %v372.i, i1 false
  br i1 %v37.i, label %bb2.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECs6oaJ7e1Ccyu_6reduce.exit

bb2.i:                                            ; preds = %entry
  %v17.i = icmp ult i64 %v22.i.i, %v1
  br i1 %v17.i, label %bb4.i, label %bb15.i

bb4.i:                                            ; preds = %bb2.i
  %v19.i = getelementptr inbounds [8 x i8], ptr %v0, i64 %v22.i.i
  %v20.i = load double, ptr %v19.i, align 8
  store double %v20.i, ptr %v26.i, align 8
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECs6oaJ7e1Ccyu_6reduce.exit

bb15.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #12
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECs6oaJ7e1Ccyu_6reduce.exit: ; preds = %entry, %bb4.i
  ret void
}

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @copy_TID_f400e0671c254a85fea60f8f618b7ca9(ptr noalias nofree nonnull readonly align 4 captures(none) %v0, i64 %v1, ptr nofree writeonly captures(address_is_null) %v2, i64 %v3) #4 {
entry:
  %v2.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #12
  %v3.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #12
  %v4.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v9.i = zext nneg i32 %v2.i to i64
  %v10.i = zext nneg i32 %v3.i to i64
  %v17.i1 = mul nuw nsw i64 %v9.i, %v10.i
  %v11.i = zext nneg i32 %v4.i to i64
  %v18.i = add nuw nsw i64 %v17.i1, %v11.i
  %v4.i3 = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #12
  %v6.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #12
  %v5.i = icmp eq i32 %v4.i3, 1
  %v7.i = icmp eq i32 %v6.i, 1
  %v8.not.not.i = and i1 %v5.i, %v7.i
  %v13.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #12
  %v14.i = icmp eq i32 %v13.i, 1
  %v15.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #12
  %v16.i = icmp eq i32 %v15.i, 1
  %v17.i4 = and i1 %v14.i, %v16.i
  %.v18.i = and i1 %v8.not.not.i, %v17.i4
  %v22.i = select i1 %.v18.i, i64 %v18.i, i64 -1
  %v23.i = icmp ult i64 %v22.i, %v3
  %or.cond1.not.i = select i1 %.v18.i, i1 %v23.i, i1 false
  %v26.i = getelementptr inbounds [4 x i8], ptr %v2, i64 %v22.i
  %v372.i = icmp ne ptr %v2, null
  %v37.i = select i1 %or.cond1.not.i, i1 %v372.i, i1 false
  br i1 %v37.i, label %bb2.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECs6oaJ7e1Ccyu_6reduce.exit

bb2.i:                                            ; preds = %entry
  %v17.i = icmp ult i64 %v22.i, %v1
  br i1 %v17.i, label %bb4.i, label %bb15.i

bb4.i:                                            ; preds = %bb2.i
  %v19.i = getelementptr inbounds [4 x i8], ptr %v0, i64 %v22.i
  %v20.i = load float, ptr %v19.i, align 4
  store float %v20.i, ptr %v26.i, align 4
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECs6oaJ7e1Ccyu_6reduce.exit

bb15.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #12
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECs6oaJ7e1Ccyu_6reduce.exit: ; preds = %entry, %bb4.i
  ret void
}

; Function Attrs: convergent nounwind
define ptx_kernel void @dot_atomic_f32(ptr noalias nofree nonnull readonly align 4 captures(none) %v0, i64 %v1, ptr noalias nofree nonnull readonly align 4 captures(none) %v2, i64 %v3, ptr nofree nonnull align 4 captures(none) %v4, i64 %v5) #5 {
entry:
  %v15 = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #12
  %v28 = shl i32 %v15, 8
  %v29 = tail call range(i32 0, 256) i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v30 = or disjoint i32 %v28, %v29
  %v13.i = zext i32 %v30 to i64
  %v14.i = shl nuw nsw i64 %v13.i, 3
  %v15.i = add nuw nsw i64 %v14.i, 8
  %v16.not.i = icmp ugt i64 %v15.i, %v1
  br i1 %v16.not.i, label %bb13.preheader.i, label %bb25.preheader.i

bb25.preheader.i:                                 ; preds = %entry
  %0 = sub nuw i64 %v1, %v14.i
  %1 = tail call i64 @llvm.usub.sat.i64(i64 %v3, i64 %v14.i)
  %.fr.i = freeze i64 %1
  %umin.i = tail call i64 @llvm.umin.i64(i64 %.fr.i, i64 %0)
  %umin15.i = tail call i64 @llvm.umin.i64(i64 %umin.i, i64 7)
  %.not18.i = icmp eq i64 %.fr.i, %umin15.i
  br i1 %.not18.i, label %bb27.i, label %bb25.preheader.split.split.i

bb25.preheader.split.split.i:                     ; preds = %bb25.preheader.i
  %v26.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v14.i
  %v27.i = load float, ptr %v26.i, align 4
  %v31.i = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v14.i
  %v32.i = load float, ptr %v31.i, align 4
  %2 = tail call float @llvm.fma.f32(float %v27.i, float %v32.i, float 0.000000e+00)
  %v23.1.i = or disjoint i64 %v14.i, 1
  %v26.1.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v23.1.i
  %v27.1.i = load float, ptr %v26.1.i, align 4
  %v31.1.i = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v23.1.i
  %v32.1.i = load float, ptr %v31.1.i, align 4
  %3 = tail call float @llvm.fma.f32(float %v27.1.i, float %v32.1.i, float %2)
  %v23.2.i = or disjoint i64 %v14.i, 2
  %v26.2.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v23.2.i
  %v27.2.i = load float, ptr %v26.2.i, align 4
  %v31.2.i = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v23.2.i
  %v32.2.i = load float, ptr %v31.2.i, align 4
  %4 = tail call float @llvm.fma.f32(float %v27.2.i, float %v32.2.i, float %3)
  %v23.3.i = or disjoint i64 %v14.i, 3
  %v26.3.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v23.3.i
  %v27.3.i = load float, ptr %v26.3.i, align 4
  %v31.3.i = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v23.3.i
  %v32.3.i = load float, ptr %v31.3.i, align 4
  %5 = tail call float @llvm.fma.f32(float %v27.3.i, float %v32.3.i, float %4)
  %v23.4.i = or disjoint i64 %v14.i, 4
  %v26.4.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v23.4.i
  %v27.4.i = load float, ptr %v26.4.i, align 4
  %v31.4.i = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v23.4.i
  %v32.4.i = load float, ptr %v31.4.i, align 4
  %6 = tail call float @llvm.fma.f32(float %v27.4.i, float %v32.4.i, float %5)
  %v23.5.i = or disjoint i64 %v14.i, 5
  %v26.5.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v23.5.i
  %v27.5.i = load float, ptr %v26.5.i, align 4
  %v31.5.i = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v23.5.i
  %v32.5.i = load float, ptr %v31.5.i, align 4
  %7 = tail call float @llvm.fma.f32(float %v27.5.i, float %v32.5.i, float %6)
  %v23.6.i = or disjoint i64 %v14.i, 6
  %v26.6.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v23.6.i
  %v27.6.i = load float, ptr %v26.6.i, align 4
  %v31.6.i = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v23.6.i
  %v32.6.i = load float, ptr %v31.6.i, align 4
  %8 = tail call float @llvm.fma.f32(float %v27.6.i, float %v32.6.i, float %7)
  %v23.7.i = or disjoint i64 %v14.i, 7
  %v26.7.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v23.7.i
  %v27.7.i = load float, ptr %v26.7.i, align 4
  %v31.7.i = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v23.7.i
  %v32.7.i = load float, ptr %v31.7.i, align 4
  %9 = tail call float @llvm.fma.f32(float %v27.7.i, float %v32.7.i, float %8)
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb0_EB4_.exit

bb13.preheader.i:                                 ; preds = %entry
  %v36.not9.i = icmp samesign ult i64 %v14.i, %v1
  br i1 %v36.not9.i, label %bb16.preheader.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb0_EB4_.exit

bb16.preheader.i:                                 ; preds = %bb13.preheader.i
  %10 = tail call i64 @llvm.usub.sat.i64(i64 %v3, i64 %v14.i)
  %11 = xor i64 %v14.i, -1
  %12 = add nsw i64 %v1, %11
  %.not19.not.i = icmp ugt i64 %10, %12
  br i1 %.not19.not.i, label %bb16.i.preheader, label %bb29.i

bb16.i.preheader:                                 ; preds = %bb16.preheader.i
  %xtraiter = and i64 %v1, 3
  %lcmp.mod.not = icmp eq i64 %xtraiter, 0
  br i1 %lcmp.mod.not, label %bb16.i.prol.loopexit, label %bb16.i.prol

bb16.i.prol:                                      ; preds = %bb16.i.preheader, %bb16.i.prol
  %v3511.i.prol = phi i64 [ %v48.i.prol, %bb16.i.prol ], [ %v14.i, %bb16.i.preheader ]
  %v3410.i.prol = phi float [ %13, %bb16.i.prol ], [ 0.000000e+00, %bb16.i.preheader ]
  %prol.iter = phi i64 [ %prol.iter.next, %bb16.i.prol ], [ 0, %bb16.i.preheader ]
  %v40.i.prol = getelementptr inbounds [4 x i8], ptr %v0, i64 %v3511.i.prol
  %v41.i.prol = load float, ptr %v40.i.prol, align 4
  %v45.i.prol = getelementptr inbounds [4 x i8], ptr %v2, i64 %v3511.i.prol
  %v46.i.prol = load float, ptr %v45.i.prol, align 4
  %13 = tail call float @llvm.fma.f32(float %v41.i.prol, float %v46.i.prol, float %v3410.i.prol)
  %v48.i.prol = add i64 %v3511.i.prol, 1
  %prol.iter.next = add i64 %prol.iter, 1
  %prol.iter.cmp.not = icmp eq i64 %prol.iter.next, %xtraiter
  br i1 %prol.iter.cmp.not, label %bb16.i.prol.loopexit, label %bb16.i.prol, !llvm.loop !5

bb16.i.prol.loopexit:                             ; preds = %bb16.i.prol, %bb16.i.preheader
  %.lcssa.unr = phi float [ poison, %bb16.i.preheader ], [ %13, %bb16.i.prol ]
  %v3511.i.unr = phi i64 [ %v14.i, %bb16.i.preheader ], [ %v48.i.prol, %bb16.i.prol ]
  %v3410.i.unr = phi float [ 0.000000e+00, %bb16.i.preheader ], [ %13, %bb16.i.prol ]
  %14 = icmp ult i64 %12, 3
  br i1 %14, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb0_EB4_.exit, label %bb16.i

bb16.i:                                           ; preds = %bb16.i.prol.loopexit, %bb16.i
  %v3511.i = phi i64 [ %v48.i.3, %bb16.i ], [ %v3511.i.unr, %bb16.i.prol.loopexit ]
  %v3410.i = phi float [ %18, %bb16.i ], [ %v3410.i.unr, %bb16.i.prol.loopexit ]
  %v40.i = getelementptr inbounds [4 x i8], ptr %v0, i64 %v3511.i
  %v41.i = load float, ptr %v40.i, align 4
  %v45.i = getelementptr inbounds [4 x i8], ptr %v2, i64 %v3511.i
  %v46.i = load float, ptr %v45.i, align 4
  %15 = tail call float @llvm.fma.f32(float %v41.i, float %v46.i, float %v3410.i)
  %v48.i = add i64 %v3511.i, 1
  %v40.i.1 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v48.i
  %v41.i.1 = load float, ptr %v40.i.1, align 4
  %v45.i.1 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v48.i
  %v46.i.1 = load float, ptr %v45.i.1, align 4
  %16 = tail call float @llvm.fma.f32(float %v41.i.1, float %v46.i.1, float %15)
  %v48.i.1 = add i64 %v3511.i, 2
  %v40.i.2 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v48.i.1
  %v41.i.2 = load float, ptr %v40.i.2, align 4
  %v45.i.2 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v48.i.1
  %v46.i.2 = load float, ptr %v45.i.2, align 4
  %17 = tail call float @llvm.fma.f32(float %v41.i.2, float %v46.i.2, float %16)
  %v48.i.2 = add i64 %v3511.i, 3
  %v40.i.3 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v48.i.2
  %v41.i.3 = load float, ptr %v40.i.3, align 4
  %v45.i.3 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v48.i.2
  %v46.i.3 = load float, ptr %v45.i.3, align 4
  %18 = tail call float @llvm.fma.f32(float %v41.i.3, float %v46.i.3, float %17)
  %v48.i.3 = add i64 %v3511.i, 4
  %exitcond.not.i.3 = icmp eq i64 %v48.i.3, %v1
  br i1 %exitcond.not.i.3, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb0_EB4_.exit, label %bb16.i

bb27.i:                                           ; preds = %bb25.preheader.i
  tail call void @llvm.trap() #12
  unreachable

bb29.i:                                           ; preds = %bb16.preheader.i
  tail call void @llvm.trap() #12
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb0_EB4_.exit: ; preds = %bb16.i.prol.loopexit, %bb16.i, %bb25.preheader.split.split.i, %bb13.preheader.i
  %v49.i = phi float [ %9, %bb25.preheader.split.split.i ], [ 0.000000e+00, %bb13.preheader.i ], [ %.lcssa.unr, %bb16.i.prol.loopexit ], [ %18, %bb16.i ]
  %v4.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v5.i = and i32 %v4.i, 31
  %v7.i = lshr i32 %v4.i, 5
  %v4.i.i.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v49.i, i32 16, i32 31) #12
  %v4.i5.i.i = fadd contract float %v49.i, %v4.i.i.i
  %v4.i1.i.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i5.i.i, i32 8, i32 31) #12
  %v4.i6.i.i = fadd contract float %v4.i5.i.i, %v4.i1.i.i
  %v4.i2.i.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i6.i.i, i32 4, i32 31) #12
  %v4.i7.i.i = fadd contract float %v4.i6.i.i, %v4.i2.i.i
  %v4.i3.i.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i7.i.i, i32 2, i32 31) #12
  %v4.i8.i.i = fadd contract float %v4.i7.i.i, %v4.i3.i.i
  %v4.i4.i.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i8.i.i, i32 1, i32 31) #12
  %v9.i = icmp eq i32 %v5.i, 0
  br i1 %v9.i, label %bb3.i, label %bb4.i

bb3.i:                                            ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb0_EB4_.exit
  %v4.i9.i.i = fadd contract float %v4.i8.i.i, %v4.i4.i.i
  %v10.i = zext nneg i32 %v7.i to i64
  %v11.i = getelementptr inbounds nuw [4 x i8], ptr addrspacecast (ptr addrspace(3) @__shared_mem_4a6d4e0ebd8eb8ec_a0778b09e3169667 to ptr), i64 %v10.i
  store float %v4.i9.i.i, ptr %v11.i, align 4
  br label %bb4.i

bb4.i:                                            ; preds = %bb3.i, %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb0_EB4_.exit
  tail call void @llvm.nvvm.barrier.cta.sync.aligned.all(i32 0) #12
  %v13.i1 = icmp eq i32 %v7.i, 0
  br i1 %v13.i1, label %bb6.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treefEB4_.exit

bb6.i:                                            ; preds = %bb4.i
  %v14.i3 = icmp samesign ugt i32 %v5.i, 7
  br i1 %v14.i3, label %bb9.i, label %bb7.i

bb7.i:                                            ; preds = %bb6.i
  %v16.i = zext nneg i32 %v5.i to i64
  %v17.i = getelementptr inbounds nuw [4 x i8], ptr addrspacecast (ptr addrspace(3) @__shared_mem_4a6d4e0ebd8eb8ec_a0778b09e3169667 to ptr), i64 %v16.i
  %v18.i = load float, ptr %v17.i, align 4
  br label %bb9.i

bb9.i:                                            ; preds = %bb7.i, %bb6.i
  %v19.i = phi float [ %v18.i, %bb7.i ], [ 0.000000e+00, %bb6.i ]
  %v4.i.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v19.i, i32 4, i32 31) #12
  %v4.i3.i = fadd contract float %v19.i, %v4.i.i
  %v4.i1.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i3.i, i32 2, i32 31) #12
  %v4.i4.i = fadd contract float %v4.i3.i, %v4.i1.i
  %v4.i2.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i4.i, i32 1, i32 31) #12
  %v4.i5.i = fadd contract float %v4.i4.i, %v4.i2.i
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treefEB4_.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treefEB4_.exit: ; preds = %bb4.i, %bb9.i
  %v26.i2 = phi float [ %v4.i5.i, %bb9.i ], [ 0.000000e+00, %bb4.i ]
  %v16 = icmp eq i32 %v29, 0
  br i1 %v16, label %bb5, label %bb12

bb5:                                              ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treefEB4_.exit
  %v18.not = icmp eq i64 %v5, 0
  br i1 %v18.not, label %bb19, label %bb7

bb7:                                              ; preds = %bb5
  %v21 = tail call i1 @llvm.nvvm.isspacep.local(ptr nonnull %v4) #12
  br i1 %v21, label %bb8, label %bb9

bb8:                                              ; preds = %bb7
  %v22 = addrspacecast ptr %v4 to ptr addrspace(5)
  %v23 = load float, ptr addrspace(5) %v22, align 4
  %v24 = fadd float %v26.i2, %v23
  store float %v24, ptr addrspace(5) %v22, align 4
  br label %bb12

bb9:                                              ; preds = %bb7
  %v25 = atomicrmw fadd ptr %v4, float %v26.i2 syncscope("device") monotonic, align 4
  br label %bb12

bb12:                                             ; preds = %bb9, %bb8, %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treefEB4_.exit
  ret void

bb19:                                             ; preds = %bb5
  tail call void @llvm.trap() #12
  unreachable
}

; Function Attrs: convergent nounwind
define ptx_kernel void @dot_atomic_f64(ptr noalias nofree nonnull readonly align 8 captures(none) %v0, i64 %v1, ptr noalias nofree nonnull readonly align 8 captures(none) %v2, i64 %v3, ptr nofree nonnull align 8 captures(none) %v4, i64 %v5) #5 {
entry:
  %v15 = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #12
  %v28 = shl i32 %v15, 8
  %v29 = tail call range(i32 0, 256) i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v30 = or disjoint i32 %v28, %v29
  %v13.i = zext i32 %v30 to i64
  %v14.i = shl nuw nsw i64 %v13.i, 3
  %v15.i = add nuw nsw i64 %v14.i, 8
  %v16.not.i = icmp ugt i64 %v15.i, %v1
  br i1 %v16.not.i, label %bb13.preheader.i, label %bb25.preheader.i

bb25.preheader.i:                                 ; preds = %entry
  %0 = sub nuw i64 %v1, %v14.i
  %1 = tail call i64 @llvm.usub.sat.i64(i64 %v3, i64 %v14.i)
  %.fr.i = freeze i64 %1
  %umin.i = tail call i64 @llvm.umin.i64(i64 %.fr.i, i64 %0)
  %umin15.i = tail call i64 @llvm.umin.i64(i64 %umin.i, i64 7)
  %.not18.i = icmp eq i64 %.fr.i, %umin15.i
  br i1 %.not18.i, label %bb27.i, label %bb25.preheader.split.split.i

bb25.preheader.split.split.i:                     ; preds = %bb25.preheader.i
  %v26.i = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v14.i
  %v27.i = load double, ptr %v26.i, align 8
  %v31.i = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v14.i
  %v32.i = load double, ptr %v31.i, align 8
  %2 = tail call double @llvm.fma.f64(double %v27.i, double %v32.i, double 0.000000e+00)
  %v23.1.i = or disjoint i64 %v14.i, 1
  %v26.1.i = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v23.1.i
  %v27.1.i = load double, ptr %v26.1.i, align 8
  %v31.1.i = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v23.1.i
  %v32.1.i = load double, ptr %v31.1.i, align 8
  %3 = tail call double @llvm.fma.f64(double %v27.1.i, double %v32.1.i, double %2)
  %v23.2.i = or disjoint i64 %v14.i, 2
  %v26.2.i = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v23.2.i
  %v27.2.i = load double, ptr %v26.2.i, align 8
  %v31.2.i = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v23.2.i
  %v32.2.i = load double, ptr %v31.2.i, align 8
  %4 = tail call double @llvm.fma.f64(double %v27.2.i, double %v32.2.i, double %3)
  %v23.3.i = or disjoint i64 %v14.i, 3
  %v26.3.i = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v23.3.i
  %v27.3.i = load double, ptr %v26.3.i, align 8
  %v31.3.i = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v23.3.i
  %v32.3.i = load double, ptr %v31.3.i, align 8
  %5 = tail call double @llvm.fma.f64(double %v27.3.i, double %v32.3.i, double %4)
  %v23.4.i = or disjoint i64 %v14.i, 4
  %v26.4.i = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v23.4.i
  %v27.4.i = load double, ptr %v26.4.i, align 8
  %v31.4.i = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v23.4.i
  %v32.4.i = load double, ptr %v31.4.i, align 8
  %6 = tail call double @llvm.fma.f64(double %v27.4.i, double %v32.4.i, double %5)
  %v23.5.i = or disjoint i64 %v14.i, 5
  %v26.5.i = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v23.5.i
  %v27.5.i = load double, ptr %v26.5.i, align 8
  %v31.5.i = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v23.5.i
  %v32.5.i = load double, ptr %v31.5.i, align 8
  %7 = tail call double @llvm.fma.f64(double %v27.5.i, double %v32.5.i, double %6)
  %v23.6.i = or disjoint i64 %v14.i, 6
  %v26.6.i = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v23.6.i
  %v27.6.i = load double, ptr %v26.6.i, align 8
  %v31.6.i = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v23.6.i
  %v32.6.i = load double, ptr %v31.6.i, align 8
  %8 = tail call double @llvm.fma.f64(double %v27.6.i, double %v32.6.i, double %7)
  %v23.7.i = or disjoint i64 %v14.i, 7
  %v26.7.i = getelementptr inbounds nuw [8 x i8], ptr %v0, i64 %v23.7.i
  %v27.7.i = load double, ptr %v26.7.i, align 8
  %v31.7.i = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v23.7.i
  %v32.7.i = load double, ptr %v31.7.i, align 8
  %9 = tail call double @llvm.fma.f64(double %v27.7.i, double %v32.7.i, double %8)
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb0_EB4_.exit

bb13.preheader.i:                                 ; preds = %entry
  %v36.not9.i = icmp samesign ult i64 %v14.i, %v1
  br i1 %v36.not9.i, label %bb16.preheader.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb0_EB4_.exit

bb16.preheader.i:                                 ; preds = %bb13.preheader.i
  %10 = tail call i64 @llvm.usub.sat.i64(i64 %v3, i64 %v14.i)
  %11 = xor i64 %v14.i, -1
  %12 = add nsw i64 %v1, %11
  %.not19.not.i = icmp ugt i64 %10, %12
  br i1 %.not19.not.i, label %bb16.i.preheader, label %bb29.i

bb16.i.preheader:                                 ; preds = %bb16.preheader.i
  %xtraiter = and i64 %v1, 3
  %lcmp.mod.not = icmp eq i64 %xtraiter, 0
  br i1 %lcmp.mod.not, label %bb16.i.prol.loopexit, label %bb16.i.prol

bb16.i.prol:                                      ; preds = %bb16.i.preheader, %bb16.i.prol
  %v3511.i.prol = phi i64 [ %v48.i.prol, %bb16.i.prol ], [ %v14.i, %bb16.i.preheader ]
  %v3410.i.prol = phi double [ %13, %bb16.i.prol ], [ 0.000000e+00, %bb16.i.preheader ]
  %prol.iter = phi i64 [ %prol.iter.next, %bb16.i.prol ], [ 0, %bb16.i.preheader ]
  %v40.i.prol = getelementptr inbounds [8 x i8], ptr %v0, i64 %v3511.i.prol
  %v41.i.prol = load double, ptr %v40.i.prol, align 8
  %v45.i.prol = getelementptr inbounds [8 x i8], ptr %v2, i64 %v3511.i.prol
  %v46.i.prol = load double, ptr %v45.i.prol, align 8
  %13 = tail call double @llvm.fma.f64(double %v41.i.prol, double %v46.i.prol, double %v3410.i.prol)
  %v48.i.prol = add i64 %v3511.i.prol, 1
  %prol.iter.next = add i64 %prol.iter, 1
  %prol.iter.cmp.not = icmp eq i64 %prol.iter.next, %xtraiter
  br i1 %prol.iter.cmp.not, label %bb16.i.prol.loopexit, label %bb16.i.prol, !llvm.loop !6

bb16.i.prol.loopexit:                             ; preds = %bb16.i.prol, %bb16.i.preheader
  %.lcssa.unr = phi double [ poison, %bb16.i.preheader ], [ %13, %bb16.i.prol ]
  %v3511.i.unr = phi i64 [ %v14.i, %bb16.i.preheader ], [ %v48.i.prol, %bb16.i.prol ]
  %v3410.i.unr = phi double [ 0.000000e+00, %bb16.i.preheader ], [ %13, %bb16.i.prol ]
  %14 = icmp ult i64 %12, 3
  br i1 %14, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb0_EB4_.exit, label %bb16.i

bb16.i:                                           ; preds = %bb16.i.prol.loopexit, %bb16.i
  %v3511.i = phi i64 [ %v48.i.3, %bb16.i ], [ %v3511.i.unr, %bb16.i.prol.loopexit ]
  %v3410.i = phi double [ %18, %bb16.i ], [ %v3410.i.unr, %bb16.i.prol.loopexit ]
  %v40.i = getelementptr inbounds [8 x i8], ptr %v0, i64 %v3511.i
  %v41.i = load double, ptr %v40.i, align 8
  %v45.i = getelementptr inbounds [8 x i8], ptr %v2, i64 %v3511.i
  %v46.i = load double, ptr %v45.i, align 8
  %15 = tail call double @llvm.fma.f64(double %v41.i, double %v46.i, double %v3410.i)
  %v48.i = add i64 %v3511.i, 1
  %v40.i.1 = getelementptr inbounds [8 x i8], ptr %v0, i64 %v48.i
  %v41.i.1 = load double, ptr %v40.i.1, align 8
  %v45.i.1 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v48.i
  %v46.i.1 = load double, ptr %v45.i.1, align 8
  %16 = tail call double @llvm.fma.f64(double %v41.i.1, double %v46.i.1, double %15)
  %v48.i.1 = add i64 %v3511.i, 2
  %v40.i.2 = getelementptr inbounds [8 x i8], ptr %v0, i64 %v48.i.1
  %v41.i.2 = load double, ptr %v40.i.2, align 8
  %v45.i.2 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v48.i.1
  %v46.i.2 = load double, ptr %v45.i.2, align 8
  %17 = tail call double @llvm.fma.f64(double %v41.i.2, double %v46.i.2, double %16)
  %v48.i.2 = add i64 %v3511.i, 3
  %v40.i.3 = getelementptr inbounds [8 x i8], ptr %v0, i64 %v48.i.2
  %v41.i.3 = load double, ptr %v40.i.3, align 8
  %v45.i.3 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v48.i.2
  %v46.i.3 = load double, ptr %v45.i.3, align 8
  %18 = tail call double @llvm.fma.f64(double %v41.i.3, double %v46.i.3, double %17)
  %v48.i.3 = add i64 %v3511.i, 4
  %exitcond.not.i.3 = icmp eq i64 %v48.i.3, %v1
  br i1 %exitcond.not.i.3, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb0_EB4_.exit, label %bb16.i

bb27.i:                                           ; preds = %bb25.preheader.i
  tail call void @llvm.trap() #12
  unreachable

bb29.i:                                           ; preds = %bb16.preheader.i
  tail call void @llvm.trap() #12
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb0_EB4_.exit: ; preds = %bb16.i.prol.loopexit, %bb16.i, %bb25.preheader.split.split.i, %bb13.preheader.i
  %v49.i = phi double [ %9, %bb25.preheader.split.split.i ], [ 0.000000e+00, %bb13.preheader.i ], [ %.lcssa.unr, %bb16.i.prol.loopexit ], [ %18, %bb16.i ]
  %v4.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v5.i = and i32 %v4.i, 31
  %v7.i = lshr i32 %v4.i, 5
  %v4.i.i.i = bitcast double %v49.i to i64
  %v5.i.i.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i.i.i, i32 16, i32 -1) #11
  %v6.i.i.i = bitcast i64 %v5.i.i.i to double
  %v4.i13.i.i = fadd contract double %v49.i, %v6.i.i.i
  %v4.i1.i.i = bitcast double %v4.i13.i.i to i64
  %v5.i2.i.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i1.i.i, i32 8, i32 -1) #11
  %v6.i3.i.i = bitcast i64 %v5.i2.i.i to double
  %v4.i14.i.i = fadd contract double %v4.i13.i.i, %v6.i3.i.i
  %v4.i4.i.i = bitcast double %v4.i14.i.i to i64
  %v5.i5.i.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i4.i.i, i32 4, i32 -1) #11
  %v6.i6.i.i = bitcast i64 %v5.i5.i.i to double
  %v4.i15.i.i = fadd contract double %v4.i14.i.i, %v6.i6.i.i
  %v4.i7.i.i = bitcast double %v4.i15.i.i to i64
  %v5.i8.i.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i7.i.i, i32 2, i32 -1) #11
  %v6.i9.i.i = bitcast i64 %v5.i8.i.i to double
  %v4.i16.i.i = fadd contract double %v4.i15.i.i, %v6.i9.i.i
  %v4.i10.i.i = bitcast double %v4.i16.i.i to i64
  %v5.i11.i.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i10.i.i, i32 1, i32 -1) #11
  %v9.i = icmp eq i32 %v5.i, 0
  br i1 %v9.i, label %bb3.i, label %bb4.i

bb3.i:                                            ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb0_EB4_.exit
  %v6.i12.i.i = bitcast i64 %v5.i11.i.i to double
  %v4.i17.i.i = fadd contract double %v4.i16.i.i, %v6.i12.i.i
  %v10.i = zext nneg i32 %v7.i to i64
  %v11.i = getelementptr inbounds nuw [8 x i8], ptr addrspacecast (ptr addrspace(3) @__shared_mem_4a6d4e0ebd8eb8ec_b4fe92e051dbfa08 to ptr), i64 %v10.i
  store double %v4.i17.i.i, ptr %v11.i, align 8
  br label %bb4.i

bb4.i:                                            ; preds = %bb3.i, %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb0_EB4_.exit
  tail call void @llvm.nvvm.barrier.cta.sync.aligned.all(i32 0) #12
  %v13.i1 = icmp eq i32 %v7.i, 0
  br i1 %v13.i1, label %bb6.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treedEB4_.exit

bb6.i:                                            ; preds = %bb4.i
  %v14.i3 = icmp samesign ugt i32 %v5.i, 7
  br i1 %v14.i3, label %bb9.i, label %bb7.i

bb7.i:                                            ; preds = %bb6.i
  %v16.i = zext nneg i32 %v5.i to i64
  %v17.i = getelementptr inbounds nuw [8 x i8], ptr addrspacecast (ptr addrspace(3) @__shared_mem_4a6d4e0ebd8eb8ec_b4fe92e051dbfa08 to ptr), i64 %v16.i
  %v18.i = load double, ptr %v17.i, align 8
  br label %bb9.i

bb9.i:                                            ; preds = %bb7.i, %bb6.i
  %v19.i = phi double [ %v18.i, %bb7.i ], [ 0.000000e+00, %bb6.i ]
  %v4.i.i = bitcast double %v19.i to i64
  %v5.i.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i.i, i32 4, i32 -1) #11
  %v6.i.i = bitcast i64 %v5.i.i to double
  %v4.i7.i = fadd contract double %v19.i, %v6.i.i
  %v4.i1.i = bitcast double %v4.i7.i to i64
  %v5.i2.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i1.i, i32 2, i32 -1) #11
  %v6.i3.i = bitcast i64 %v5.i2.i to double
  %v4.i8.i = fadd contract double %v4.i7.i, %v6.i3.i
  %v4.i4.i = bitcast double %v4.i8.i to i64
  %v5.i5.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i4.i, i32 1, i32 -1) #11
  %v6.i6.i = bitcast i64 %v5.i5.i to double
  %v4.i9.i = fadd contract double %v4.i8.i, %v6.i6.i
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treedEB4_.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treedEB4_.exit: ; preds = %bb4.i, %bb9.i
  %v26.i2 = phi double [ %v4.i9.i, %bb9.i ], [ 0.000000e+00, %bb4.i ]
  %v16 = icmp eq i32 %v29, 0
  br i1 %v16, label %bb5, label %bb12

bb5:                                              ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treedEB4_.exit
  %v18.not = icmp eq i64 %v5, 0
  br i1 %v18.not, label %bb19, label %bb7

bb7:                                              ; preds = %bb5
  %v21 = tail call i1 @llvm.nvvm.isspacep.local(ptr nonnull %v4) #12
  br i1 %v21, label %bb8, label %bb9

bb8:                                              ; preds = %bb7
  %v22 = addrspacecast ptr %v4 to ptr addrspace(5)
  %v23 = load double, ptr addrspace(5) %v22, align 8
  %v24 = fadd double %v26.i2, %v23
  store double %v24, ptr addrspace(5) %v22, align 8
  br label %bb12

bb9:                                              ; preds = %bb7
  %v25 = atomicrmw fadd ptr %v4, double %v26.i2 syncscope("device") monotonic, align 8
  br label %bb12

bb12:                                             ; preds = %bb9, %bb8, %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treedEB4_.exit
  ret void

bb19:                                             ; preds = %bb5
  tail call void @llvm.trap() #12
  unreachable
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 0, 2147483647) i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.nvvm.isspacep.local(ptr captures(none)) #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 1025) i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 0, 1024) i32 @llvm.nvvm.read.ptx.sreg.tid.x() #6

; Function Attrs: cold noreturn nounwind memory(inaccessiblemem: write)
declare void @llvm.trap() #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 1025) i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 65536) i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 65) i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 65536) i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #6

; Function Attrs: convergent nocallback nounwind
declare void @llvm.nvvm.barrier.cta.sync.aligned.all(i32) #8

; Function Attrs: convergent nocallback nounwind memory(inaccessiblemem: readwrite)
declare float @llvm.nvvm.shfl.sync.bfly.f32(i32, float, i32, i32) #9

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fma.f32(float, float, float) #10

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fma.f64(double, double, double) #10

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.umin.i64(i64, i64) #10

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.usub.sat.i64(i64, i64) #10

attributes #0 = { convergent nounwind "target-cpu"="sm_120a" }
attributes #1 = { convergent norecurse nounwind memory(inaccessiblemem: readwrite) "target-cpu"="sm_120a" }
attributes #2 = { convergent norecurse nounwind "target-cpu"="sm_120a" }
attributes #3 = { convergent nounwind memory(argmem: read, inaccessiblemem: write) "target-cpu"="sm_120a" }
attributes #4 = { convergent nounwind memory(argmem: readwrite, inaccessiblemem: write) "target-cpu"="sm_120a" }
attributes #5 = { convergent nounwind "nvvm.reqntid"="256,1,1" "target-cpu"="sm_120a" }
attributes #6 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) "target-cpu"="sm_120a" }
attributes #7 = { cold noreturn nounwind memory(inaccessiblemem: write) "target-cpu"="sm_120a" }
attributes #8 = { convergent nocallback nounwind "target-cpu"="sm_120a" }
attributes #9 = { convergent nocallback nounwind memory(inaccessiblemem: readwrite) "target-cpu"="sm_120a" }
attributes #10 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #11 = { convergent nounwind }
attributes #12 = { convergent }

!nvvm.annotations = !{}
!llvm.ident = !{!0}
!nvvmir.version = !{!1}

!0 = !{!"clang version 3.8.0 (tags/RELEASE_380/final)"}
!1 = !{i32 2, i32 0}
!2 = distinct !{!2, !3}
!3 = !{!"llvm.loop.unroll.disable"}
!4 = distinct !{!4, !3}
!5 = distinct !{!5, !3}
!6 = distinct !{!6, !3}
