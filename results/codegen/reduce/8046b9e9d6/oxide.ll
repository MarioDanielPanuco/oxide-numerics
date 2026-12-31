; ModuleID = 'builtin.module'
source_filename = "reduce"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"

; shared source: reduce::kernels::cuda_oxide_codegen_v1_cuda_oxide_kernel_246e25db_sum_partials_f64::W
@__shared_mem_ddea6925b9c19e39_a68dfa78ca714a7e = addrspace(3) global [8 x double] zeroinitializer, align 8
; shared source: reduce::kernels::cuda_oxide_codegen_v1_cuda_oxide_kernel_246e25db_dot_atomic_f32::W
@__shared_mem_ddea6925b9c19e39_8be2cd483783aa7a = addrspace(3) global [8 x float] zeroinitializer, align 4
; shared source: reduce::kernels::cuda_oxide_codegen_v1_cuda_oxide_kernel_246e25db_dot_partials_unchecked_f32::W
@__shared_mem_ddea6925b9c19e39_5a544c33e372380a = addrspace(3) global [8 x float] zeroinitializer, align 4
; shared source: reduce::kernels::cuda_oxide_codegen_v1_cuda_oxide_kernel_246e25db_dot_partials_unchecked_f64::W
@__shared_mem_ddea6925b9c19e39_b6e8cc1c2553da89 = addrspace(3) global [8 x double] zeroinitializer, align 8
; shared source: reduce::kernels::cuda_oxide_codegen_v1_cuda_oxide_kernel_246e25db_dot_atomic_f64::W
@__shared_mem_ddea6925b9c19e39_e8778d307965b9b9 = addrspace(3) global [8 x double] zeroinitializer, align 8
; shared source: reduce::kernels::cuda_oxide_codegen_v1_cuda_oxide_kernel_246e25db_dot_partials_f32::W
@__shared_mem_ddea6925b9c19e39_697506f09a8890c1 = addrspace(3) global [8 x float] zeroinitializer, align 4
; shared source: reduce::kernels::cuda_oxide_codegen_v1_cuda_oxide_kernel_246e25db_sum_partials_f32::W
@__shared_mem_ddea6925b9c19e39_fa658ea296e864c9 = addrspace(3) global [8 x float] zeroinitializer, align 4
; shared source: reduce::kernels::cuda_oxide_codegen_v1_cuda_oxide_kernel_246e25db_dot_partials_f64::W
@__shared_mem_ddea6925b9c19e39_159e12c6ce128656 = addrspace(3) global [8 x double] zeroinitializer, align 8
declare i32 @llvm.nvvm.read.ptx.sreg.ctaid.x()
declare i32 @llvm.nvvm.read.ptx.sreg.tid.x()
declare i32 @llvm.nvvm.read.ptx.sreg.ntid.x()

define ptx_kernel void @dot_partials_f64(ptr nonnull align 8 noalias %v0, i64 %v1, ptr nonnull align 8 noalias %v2, i64 %v3, ptr %v4, i64 %v5) #0 {
entry:
  %v6 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v1, 1
  %v8 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v9 = insertvalue { ptr, i64 } %v8, i64 %v3, 1
  %v10 = insertvalue { ptr, i64 } undef, ptr %v4, 0
  %v11 = insertvalue { ptr, i64 } %v10, i64 %v5, 1
  br label %bb0
bb0:
  %v12 = phi { ptr, i64 } [ %v7, %entry ]
  %v13 = phi { ptr, i64 } [ %v9, %entry ]
  %v14 = phi { ptr, i64 } [ %v11, %entry ]
  br label %bb1
bb1:
  br label %bb2
bb2:
  br label %bb3
bb3:
  %v15 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb11
bb4:
  %v16 = zext i32 %v34 to i64
  %v17 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb5
bb5:
  %v18 = icmp eq i32 %v17, 0
  br i1 %v18, label %bb6, label %bb9
bb6:
  %v19 = extractvalue { ptr, i64 } %v14, 1
  %v20 = icmp ult i64 %v16, %v19
  %v21 = xor i1 %v20, 1
  br i1 %v21, label %bb8, label %bb7
bb7:
  %v22 = extractvalue { ptr, i64 } %v14, 0
  %v23 = getelementptr inbounds double, ptr %v22, i64 %v16
  store double %v33, ptr %v23, align 8
  br label %bb10
bb8:
  br label %bb10
bb9:
  br label %bb10
bb10:
  ret void
bb11:
  %v24 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb12
bb12:
  %v25 = mul i32 %v15, %v24
  %v26 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb13
bb13:
  %v27 = add i32 %v25, %v26
  %v28 = extractvalue { ptr, i64 } %v12, 0
  %v29 = extractvalue { ptr, i64 } %v12, 1
  %v30 = extractvalue { ptr, i64 } %v13, 0
  %v31 = extractvalue { ptr, i64 } %v13, 1
  %v32 = call double @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb0_EB4_(ptr %v28, i64 %v29, ptr %v30, i64 %v31, i32 %v27) #0
  br label %bb14
bb14:
  %v33 = call double @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treedEB4_(double %v32, ptr addrspace(3) @__shared_mem_ddea6925b9c19e39_159e12c6ce128656) #0
  br label %bb15
bb15:
  %v34 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb4
}

define ptx_kernel void @copy_TID_874f86149285a0dc63554178c7340dfa(ptr nonnull align 8 noalias %v0, i64 %v1, ptr %v2, i64 %v3) #0 {
entry:
  %v4 = alloca {  }, align 1
  %v5 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v6 = insertvalue { ptr, i64 } %v5, i64 %v1, 1
  %v7 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v8 = insertvalue { ptr, i64 } %v7, i64 %v3, 1
  br label %bb0
bb0:
  %v9 = phi { ptr, i64 } [ %v6, %entry ]
  %v10 = phi { ptr, i64 } [ %v8, %entry ]
  %v11 = extractvalue { ptr, i64 } %v9, 0
  %v12 = extractvalue { ptr, i64 } %v9, 1
  %v13 = extractvalue { ptr, i64 } %v10, 0
  %v14 = extractvalue { ptr, i64 } %v10, 1
  call void @_RINvNtCsj3fCfUkkUF9_6reduce7kernels4copydEB4_(ptr %v11, i64 %v12, ptr %v13, i64 %v14, ptr %v4) #0
  br label %bb1
bb1:
  ret void
}

declare void @llvm.trap()

define ptx_kernel void @sum_partials_f32(ptr nonnull align 4 noalias %v0, i64 %v1, ptr %v2, i64 %v3) #0 {
entry:
  %v4 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v5 = insertvalue { ptr, i64 } %v4, i64 %v1, 1
  %v6 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v3, 1
  br label %bb0
bb0:
  %v8 = phi { ptr, i64 } [ %v5, %entry ]
  %v9 = phi { ptr, i64 } [ %v7, %entry ]
  br label %bb1
bb1:
  br label %bb2
bb2:
  br label %bb3
bb3:
  %v10 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb12
bb4:
  %v11 = phi float [ %v20, %bb7 ], [ 0.0, %bb14 ]
  %v12 = phi i64 [ %v21, %bb7 ], [ %v31, %bb14 ]
  %v13 = extractvalue { ptr, i64 } %v8, 1
  %v14 = icmp ult i64 %v12, %v13
  %v15 = xor i1 %v14, 1
  br i1 %v15, label %bb8, label %bb5
bb5:
  %v16 = icmp ult i64 %v12, %v13
  br i1 %v16, label %bb6, label %bb16
bb6:
  br label %bb7
bb7:
  %v17 = extractvalue { ptr, i64 } %v8, 0
  %v18 = getelementptr inbounds float, ptr %v17, i64 %v12
  %v19 = load float, ptr %v18, align 4
  %v20 = fadd contract float %v11, %v19
  %v21 = add i64 %v12, 256
  br label %bb4
bb8:
  %v22 = call float @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treefEB4_(float %v11, ptr addrspace(3) @__shared_mem_ddea6925b9c19e39_fa658ea296e864c9) #0
  br label %bb15
bb9:
  %v23 = extractvalue { ptr, i64 } %v9, 1
  %v24 = icmp eq i64 %v23, 0
  %v25 = xor i1 %v24, 1
  br i1 %v25, label %bb10, label %bb11
bb10:
  %v26 = extractvalue { ptr, i64 } %v9, 0
  store float %v22, ptr %v26, align 4
  br label %bb11
bb11:
  ret void
bb12:
  %v27 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb13
bb13:
  %v28 = mul i32 %v10, %v27
  %v29 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb14
bb14:
  %v30 = add i32 %v28, %v29
  %v31 = zext i32 %v30 to i64
  br label %bb4
bb15:
  %v32 = icmp eq i64 %v31, 0
  br i1 %v32, label %bb9, label %bb11
bb16:
  call void @llvm.trap() #0
  unreachable
}

define ptx_kernel void @dot_partials_f32(ptr nonnull align 4 noalias %v0, i64 %v1, ptr nonnull align 4 noalias %v2, i64 %v3, ptr %v4, i64 %v5) #0 {
entry:
  %v6 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v1, 1
  %v8 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v9 = insertvalue { ptr, i64 } %v8, i64 %v3, 1
  %v10 = insertvalue { ptr, i64 } undef, ptr %v4, 0
  %v11 = insertvalue { ptr, i64 } %v10, i64 %v5, 1
  br label %bb0
bb0:
  %v12 = phi { ptr, i64 } [ %v7, %entry ]
  %v13 = phi { ptr, i64 } [ %v9, %entry ]
  %v14 = phi { ptr, i64 } [ %v11, %entry ]
  br label %bb1
bb1:
  br label %bb2
bb2:
  br label %bb3
bb3:
  %v15 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb11
bb4:
  %v16 = zext i32 %v34 to i64
  %v17 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb5
bb5:
  %v18 = icmp eq i32 %v17, 0
  br i1 %v18, label %bb6, label %bb9
bb6:
  %v19 = extractvalue { ptr, i64 } %v14, 1
  %v20 = icmp ult i64 %v16, %v19
  %v21 = xor i1 %v20, 1
  br i1 %v21, label %bb8, label %bb7
bb7:
  %v22 = extractvalue { ptr, i64 } %v14, 0
  %v23 = getelementptr inbounds float, ptr %v22, i64 %v16
  store float %v33, ptr %v23, align 4
  br label %bb10
bb8:
  br label %bb10
bb9:
  br label %bb10
bb10:
  ret void
bb11:
  %v24 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb12
bb12:
  %v25 = mul i32 %v15, %v24
  %v26 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb13
bb13:
  %v27 = add i32 %v25, %v26
  %v28 = extractvalue { ptr, i64 } %v12, 0
  %v29 = extractvalue { ptr, i64 } %v12, 1
  %v30 = extractvalue { ptr, i64 } %v13, 0
  %v31 = extractvalue { ptr, i64 } %v13, 1
  %v32 = call float @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb0_EB4_(ptr %v28, i64 %v29, ptr %v30, i64 %v31, i32 %v27) #0
  br label %bb14
bb14:
  %v33 = call float @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treefEB4_(float %v32, ptr addrspace(3) @__shared_mem_ddea6925b9c19e39_697506f09a8890c1) #0
  br label %bb15
bb15:
  %v34 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb4
}

declare i1 @llvm.nvvm.isspacep.local(ptr)

define ptx_kernel void @dot_atomic_f64(ptr nonnull align 8 noalias %v0, i64 %v1, ptr nonnull align 8 noalias %v2, i64 %v3, ptr nonnull align 8 %v4, i64 %v5) #0 {
entry:
  %v6 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v1, 1
  %v8 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v9 = insertvalue { ptr, i64 } %v8, i64 %v3, 1
  %v10 = insertvalue { ptr, i64 } undef, ptr %v4, 0
  %v11 = insertvalue { ptr, i64 } %v10, i64 %v5, 1
  br label %bb0
bb0:
  %v12 = phi { ptr, i64 } [ %v7, %entry ]
  %v13 = phi { ptr, i64 } [ %v9, %entry ]
  %v14 = phi { ptr, i64 } [ %v11, %entry ]
  br label %bb1
bb1:
  br label %bb2
bb2:
  br label %bb3
bb3:
  %v15 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb13
bb4:
  %v16 = icmp eq i32 %v37, 0
  br i1 %v16, label %bb5, label %bb11
bb5:
  %v17 = extractvalue { ptr, i64 } %v14, 1
  %v18 = icmp ult i64 0, %v17
  br i1 %v18, label %bb6, label %bb19
bb6:
  br label %bb7
bb7:
  %v19 = extractvalue { ptr, i64 } %v14, 0
  %v20 = getelementptr inbounds { { double } }, ptr %v19, i64 0
  %v21 = call i1 @llvm.nvvm.isspacep.local(ptr %v20) #0
  br i1 %v21, label %bb8, label %bb9
bb8:
  %v22 = addrspacecast ptr %v20 to ptr addrspace(5)
  %v23 = load double, ptr addrspace(5) %v22, align 8
  %v24 = fadd double %v23, %v36
  store double %v24, ptr addrspace(5) %v22, align 8
  br label %bb10
bb9:
  %v25 = atomicrmw fadd ptr %v20, double %v36 syncscope("device") monotonic
  br label %bb10
bb10:
  %v26 = phi double [ %v23, %bb8 ], [ %v25, %bb9 ]
  br label %bb18
bb11:
  br label %bb12
bb12:
  ret void
bb13:
  %v27 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb14
bb14:
  %v28 = mul i32 %v15, %v27
  %v29 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb15
bb15:
  %v30 = add i32 %v28, %v29
  %v31 = extractvalue { ptr, i64 } %v12, 0
  %v32 = extractvalue { ptr, i64 } %v12, 1
  %v33 = extractvalue { ptr, i64 } %v13, 0
  %v34 = extractvalue { ptr, i64 } %v13, 1
  %v35 = call double @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb0_EB4_(ptr %v31, i64 %v32, ptr %v33, i64 %v34, i32 %v30) #0
  br label %bb16
bb16:
  %v36 = call double @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treedEB4_(double %v35, ptr addrspace(3) @__shared_mem_ddea6925b9c19e39_e8778d307965b9b9) #0
  br label %bb17
bb17:
  %v37 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb4
bb18:
  br label %bb12
bb19:
  call void @llvm.trap() #0
  unreachable
}

define ptx_kernel void @dot_partials_unchecked_f64(ptr nonnull align 8 noalias %v0, i64 %v1, ptr nonnull align 8 noalias %v2, i64 %v3, ptr %v4, i64 %v5) #0 {
entry:
  %v6 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v1, 1
  %v8 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v9 = insertvalue { ptr, i64 } %v8, i64 %v3, 1
  %v10 = insertvalue { ptr, i64 } undef, ptr %v4, 0
  %v11 = insertvalue { ptr, i64 } %v10, i64 %v5, 1
  br label %bb0
bb0:
  %v12 = phi { ptr, i64 } [ %v7, %entry ]
  %v13 = phi { ptr, i64 } [ %v9, %entry ]
  %v14 = phi { ptr, i64 } [ %v11, %entry ]
  br label %bb1
bb1:
  br label %bb2
bb2:
  br label %bb3
bb3:
  %v15 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb11
bb4:
  %v16 = zext i32 %v34 to i64
  %v17 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb5
bb5:
  %v18 = icmp eq i32 %v17, 0
  br i1 %v18, label %bb6, label %bb9
bb6:
  %v19 = extractvalue { ptr, i64 } %v14, 1
  %v20 = icmp ult i64 %v16, %v19
  %v21 = xor i1 %v20, 1
  br i1 %v21, label %bb8, label %bb7
bb7:
  %v22 = extractvalue { ptr, i64 } %v14, 0
  %v23 = getelementptr inbounds double, ptr %v22, i64 %v16
  store double %v33, ptr %v23, align 8
  br label %bb10
bb8:
  br label %bb10
bb9:
  br label %bb10
bb10:
  ret void
bb11:
  %v24 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb12
bb12:
  %v25 = mul i32 %v15, %v24
  %v26 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb13
bb13:
  %v27 = add i32 %v25, %v26
  %v28 = extractvalue { ptr, i64 } %v12, 0
  %v29 = extractvalue { ptr, i64 } %v12, 1
  %v30 = extractvalue { ptr, i64 } %v13, 0
  %v31 = extractvalue { ptr, i64 } %v13, 1
  %v32 = call double @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb1_EB4_(ptr %v28, i64 %v29, ptr %v30, i64 %v31, i32 %v27) #0
  br label %bb14
bb14:
  %v33 = call double @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treedEB4_(double %v32, ptr addrspace(3) @__shared_mem_ddea6925b9c19e39_b6e8cc1c2553da89) #0
  br label %bb15
bb15:
  %v34 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb4
}

define ptx_kernel void @dot_partials_unchecked_f32(ptr nonnull align 4 noalias %v0, i64 %v1, ptr nonnull align 4 noalias %v2, i64 %v3, ptr %v4, i64 %v5) #0 {
entry:
  %v6 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v1, 1
  %v8 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v9 = insertvalue { ptr, i64 } %v8, i64 %v3, 1
  %v10 = insertvalue { ptr, i64 } undef, ptr %v4, 0
  %v11 = insertvalue { ptr, i64 } %v10, i64 %v5, 1
  br label %bb0
bb0:
  %v12 = phi { ptr, i64 } [ %v7, %entry ]
  %v13 = phi { ptr, i64 } [ %v9, %entry ]
  %v14 = phi { ptr, i64 } [ %v11, %entry ]
  br label %bb1
bb1:
  br label %bb2
bb2:
  br label %bb3
bb3:
  %v15 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb11
bb4:
  %v16 = zext i32 %v34 to i64
  %v17 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb5
bb5:
  %v18 = icmp eq i32 %v17, 0
  br i1 %v18, label %bb6, label %bb9
bb6:
  %v19 = extractvalue { ptr, i64 } %v14, 1
  %v20 = icmp ult i64 %v16, %v19
  %v21 = xor i1 %v20, 1
  br i1 %v21, label %bb8, label %bb7
bb7:
  %v22 = extractvalue { ptr, i64 } %v14, 0
  %v23 = getelementptr inbounds float, ptr %v22, i64 %v16
  store float %v33, ptr %v23, align 4
  br label %bb10
bb8:
  br label %bb10
bb9:
  br label %bb10
bb10:
  ret void
bb11:
  %v24 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb12
bb12:
  %v25 = mul i32 %v15, %v24
  %v26 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb13
bb13:
  %v27 = add i32 %v25, %v26
  %v28 = extractvalue { ptr, i64 } %v12, 0
  %v29 = extractvalue { ptr, i64 } %v12, 1
  %v30 = extractvalue { ptr, i64 } %v13, 0
  %v31 = extractvalue { ptr, i64 } %v13, 1
  %v32 = call float @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb1_EB4_(ptr %v28, i64 %v29, ptr %v30, i64 %v31, i32 %v27) #0
  br label %bb14
bb14:
  %v33 = call float @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treefEB4_(float %v32, ptr addrspace(3) @__shared_mem_ddea6925b9c19e39_5a544c33e372380a) #0
  br label %bb15
bb15:
  %v34 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb4
}

define ptx_kernel void @dot_atomic_f32(ptr nonnull align 4 noalias %v0, i64 %v1, ptr nonnull align 4 noalias %v2, i64 %v3, ptr nonnull align 4 %v4, i64 %v5) #0 {
entry:
  %v6 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v1, 1
  %v8 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v9 = insertvalue { ptr, i64 } %v8, i64 %v3, 1
  %v10 = insertvalue { ptr, i64 } undef, ptr %v4, 0
  %v11 = insertvalue { ptr, i64 } %v10, i64 %v5, 1
  br label %bb0
bb0:
  %v12 = phi { ptr, i64 } [ %v7, %entry ]
  %v13 = phi { ptr, i64 } [ %v9, %entry ]
  %v14 = phi { ptr, i64 } [ %v11, %entry ]
  br label %bb1
bb1:
  br label %bb2
bb2:
  br label %bb3
bb3:
  %v15 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb13
bb4:
  %v16 = icmp eq i32 %v37, 0
  br i1 %v16, label %bb5, label %bb11
bb5:
  %v17 = extractvalue { ptr, i64 } %v14, 1
  %v18 = icmp ult i64 0, %v17
  br i1 %v18, label %bb6, label %bb19
bb6:
  br label %bb7
bb7:
  %v19 = extractvalue { ptr, i64 } %v14, 0
  %v20 = getelementptr inbounds { { float } }, ptr %v19, i64 0
  %v21 = call i1 @llvm.nvvm.isspacep.local(ptr %v20) #0
  br i1 %v21, label %bb8, label %bb9
bb8:
  %v22 = addrspacecast ptr %v20 to ptr addrspace(5)
  %v23 = load float, ptr addrspace(5) %v22, align 4
  %v24 = fadd float %v23, %v36
  store float %v24, ptr addrspace(5) %v22, align 4
  br label %bb10
bb9:
  %v25 = atomicrmw fadd ptr %v20, float %v36 syncscope("device") monotonic
  br label %bb10
bb10:
  %v26 = phi float [ %v23, %bb8 ], [ %v25, %bb9 ]
  br label %bb18
bb11:
  br label %bb12
bb12:
  ret void
bb13:
  %v27 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb14
bb14:
  %v28 = mul i32 %v15, %v27
  %v29 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb15
bb15:
  %v30 = add i32 %v28, %v29
  %v31 = extractvalue { ptr, i64 } %v12, 0
  %v32 = extractvalue { ptr, i64 } %v12, 1
  %v33 = extractvalue { ptr, i64 } %v13, 0
  %v34 = extractvalue { ptr, i64 } %v13, 1
  %v35 = call float @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb0_EB4_(ptr %v31, i64 %v32, ptr %v33, i64 %v34, i32 %v30) #0
  br label %bb16
bb16:
  %v36 = call float @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treefEB4_(float %v35, ptr addrspace(3) @__shared_mem_ddea6925b9c19e39_8be2cd483783aa7a) #0
  br label %bb17
bb17:
  %v37 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb4
bb18:
  br label %bb12
bb19:
  call void @llvm.trap() #0
  unreachable
}

define ptx_kernel void @sum_partials_f64(ptr nonnull align 8 noalias %v0, i64 %v1, ptr %v2, i64 %v3) #0 {
entry:
  %v4 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v5 = insertvalue { ptr, i64 } %v4, i64 %v1, 1
  %v6 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v3, 1
  br label %bb0
bb0:
  %v8 = phi { ptr, i64 } [ %v5, %entry ]
  %v9 = phi { ptr, i64 } [ %v7, %entry ]
  br label %bb1
bb1:
  br label %bb2
bb2:
  br label %bb3
bb3:
  %v10 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb12
bb4:
  %v11 = phi double [ %v20, %bb7 ], [ 0.0, %bb14 ]
  %v12 = phi i64 [ %v21, %bb7 ], [ %v31, %bb14 ]
  %v13 = extractvalue { ptr, i64 } %v8, 1
  %v14 = icmp ult i64 %v12, %v13
  %v15 = xor i1 %v14, 1
  br i1 %v15, label %bb8, label %bb5
bb5:
  %v16 = icmp ult i64 %v12, %v13
  br i1 %v16, label %bb6, label %bb16
bb6:
  br label %bb7
bb7:
  %v17 = extractvalue { ptr, i64 } %v8, 0
  %v18 = getelementptr inbounds double, ptr %v17, i64 %v12
  %v19 = load double, ptr %v18, align 8
  %v20 = fadd contract double %v11, %v19
  %v21 = add i64 %v12, 256
  br label %bb4
bb8:
  %v22 = call double @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treedEB4_(double %v11, ptr addrspace(3) @__shared_mem_ddea6925b9c19e39_a68dfa78ca714a7e) #0
  br label %bb15
bb9:
  %v23 = extractvalue { ptr, i64 } %v9, 1
  %v24 = icmp eq i64 %v23, 0
  %v25 = xor i1 %v24, 1
  br i1 %v25, label %bb10, label %bb11
bb10:
  %v26 = extractvalue { ptr, i64 } %v9, 0
  store double %v22, ptr %v26, align 8
  br label %bb11
bb11:
  ret void
bb12:
  %v27 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb13
bb13:
  %v28 = mul i32 %v10, %v27
  %v29 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb14
bb14:
  %v30 = add i32 %v28, %v29
  %v31 = zext i32 %v30 to i64
  br label %bb4
bb15:
  %v32 = icmp eq i64 %v31, 0
  br i1 %v32, label %bb9, label %bb11
bb16:
  call void @llvm.trap() #0
  unreachable
}

define ptx_kernel void @copy_TID_d104e572242ff56879addea7a2c0f3b0(ptr nonnull align 4 noalias %v0, i64 %v1, ptr %v2, i64 %v3) #0 {
entry:
  %v4 = alloca {  }, align 1
  %v5 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v6 = insertvalue { ptr, i64 } %v5, i64 %v1, 1
  %v7 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v8 = insertvalue { ptr, i64 } %v7, i64 %v3, 1
  br label %bb0
bb0:
  %v9 = phi { ptr, i64 } [ %v6, %entry ]
  %v10 = phi { ptr, i64 } [ %v8, %entry ]
  %v11 = extractvalue { ptr, i64 } %v9, 0
  %v12 = extractvalue { ptr, i64 } %v9, 1
  %v13 = extractvalue { ptr, i64 } %v10, 0
  %v14 = extractvalue { ptr, i64 } %v10, 1
  call void @_RINvNtCsj3fCfUkkUF9_6reduce7kernels4copyfEB4_(ptr %v11, i64 %v12, ptr %v13, i64 %v14, ptr %v4) #0
  br label %bb1
bb1:
  ret void
}

define double @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb0_EB4_(ptr %v0, i64 %v1, ptr %v2, i64 %v3, i32 %v4) #0 {
entry:
  %v5 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v6 = insertvalue { ptr, i64 } %v5, i64 %v1, 1
  %v7 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v8 = insertvalue { ptr, i64 } %v7, i64 %v3, 1
  br label %bb0
bb0:
  %v9 = phi { ptr, i64 } [ %v6, %entry ]
  %v10 = phi { ptr, i64 } [ %v8, %entry ]
  %v11 = phi i32 [ %v4, %entry ]
  %v12 = extractvalue { ptr, i64 } %v9, 1
  %v13 = zext i32 %v11 to i64
  %v14 = mul i64 %v13, 8
  %v15 = add i64 %v14, 8
  %v16 = icmp ule i64 %v15, %v12
  %v17 = xor i1 %v16, 1
  br i1 %v17, label %bb12, label %bb1
bb1:
  br label %bb3
bb2:
  unreachable
bb3:
  br label %bb4
bb4:
  %v18 = phi double [ 0.0, %bb3 ], [ %v33, %bb11 ]
  %v19 = phi i64 [ 0, %bb3 ], [ %v58, %bb11 ]
  %v20 = icmp ult i64 %v19, 8
  %v21 = xor i1 %v20, 1
  br i1 %v21, label %bb23, label %bb22
bb5:
  %v22 = extractvalue { i64, i64 } %v62, 1
  %v23 = add i64 %v14, %v22
  %v24 = icmp ult i64 %v23, %v12
  br i1 %v24, label %bb6, label %bb26
bb6:
  br label %bb8
bb7:
  br label %bb21
bb8:
  %v25 = extractvalue { ptr, i64 } %v9, 0
  %v26 = getelementptr inbounds double, ptr %v25, i64 %v23
  %v27 = load double, ptr %v26, align 8
  %v28 = extractvalue { ptr, i64 } %v10, 1
  %v29 = icmp ult i64 %v23, %v28
  br i1 %v29, label %bb9, label %bb27
bb9:
  br label %bb10
bb10:
  %v30 = extractvalue { ptr, i64 } %v10, 0
  %v31 = getelementptr inbounds double, ptr %v30, i64 %v23
  %v32 = load double, ptr %v31, align 8
  %v33 = call double @_f64_as_oxnum_real__Real___mul_add(double %v27, double %v32, double %v18) #0
  br label %bb11
bb11:
  br label %bb4
bb12:
  br label %bb13
bb13:
  %v34 = phi double [ 0.0, %bb12 ], [ %v47, %bb19 ]
  %v35 = phi i64 [ %v14, %bb12 ], [ %v48, %bb19 ]
  %v36 = icmp ult i64 %v35, %v12
  %v37 = xor i1 %v36, 1
  br i1 %v37, label %bb20, label %bb14
bb14:
  %v38 = icmp ult i64 %v35, %v12
  br i1 %v38, label %bb15, label %bb28
bb15:
  br label %bb16
bb16:
  %v39 = extractvalue { ptr, i64 } %v9, 0
  %v40 = getelementptr inbounds double, ptr %v39, i64 %v35
  %v41 = load double, ptr %v40, align 8
  %v42 = extractvalue { ptr, i64 } %v10, 1
  %v43 = icmp ult i64 %v35, %v42
  br i1 %v43, label %bb17, label %bb29
bb17:
  br label %bb18
bb18:
  %v44 = extractvalue { ptr, i64 } %v10, 0
  %v45 = getelementptr inbounds double, ptr %v44, i64 %v35
  %v46 = load double, ptr %v45, align 8
  %v47 = call double @_f64_as_oxnum_real__Real___mul_add(double %v41, double %v46, double %v34) #0
  br label %bb19
bb19:
  %v48 = add i64 %v35, 1
  br label %bb13
bb20:
  br label %bb21
bb21:
  %v49 = phi double [ %v18, %bb7 ], [ %v34, %bb20 ]
  ret double %v49
bb22:
  %v50 = add i64 %v19, 1
  %v51 = insertvalue { i64, i64 } undef, i64 1, 0
  %v52 = insertvalue { i64, i64 } %v51, i64 %v19, 1
  %v53 = extractvalue { i64, i64 } %v52, 0
  %v54 = extractvalue { i64, i64 } %v52, 1
  br label %bb24
bb23:
  %v55 = insertvalue { i64, i64 } undef, i64 0, 0
  %v56 = extractvalue { i64, i64 } %v55, 0
  %v57 = extractvalue { i64, i64 } %v55, 1
  br label %bb24
bb24:
  %v58 = phi i64 [ %v50, %bb22 ], [ %v19, %bb23 ]
  %v59 = phi i64 [ %v53, %bb22 ], [ %v56, %bb23 ]
  %v60 = phi i64 [ %v54, %bb22 ], [ %v57, %bb23 ]
  %v61 = insertvalue { i64, i64 } undef, i64 %v59, 0
  %v62 = insertvalue { i64, i64 } %v61, i64 %v60, 1
  %v63 = extractvalue { i64, i64 } %v62, 0
  %v64 = bitcast i64 %v63 to i64
  %v65 = icmp eq i64 %v64, 0
  br i1 %v65, label %bb7, label %bb25
bb25:
  %v66 = icmp eq i64 %v64, 1
  br i1 %v66, label %bb5, label %bb2
bb26:
  call void @llvm.trap() #0
  unreachable
bb27:
  call void @llvm.trap() #0
  unreachable
bb28:
  call void @llvm.trap() #0
  unreachable
bb29:
  call void @llvm.trap() #0
  unreachable
}

declare void @llvm.nvvm.barrier.cta.sync.aligned.all(i32) #0

define double @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treedEB4_(double %v0, ptr addrspace(3) %v1) #0 {
entry:
  br label %bb0
bb0:
  %v2 = phi double [ %v0, %entry ]
  %v3 = phi ptr addrspace(3) [ %v1, %entry ]
  %v4 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb1
bb1:
  %v5 = and i32 %v4, 31
  %v6 = and i32 5, 31
  %v7 = lshr i32 %v4, %v6
  %v8 = call double @_RINvNtCsj3fCfUkkUF9_6reduce7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treedEB4_(double %v2) #0
  br label %bb18
bb2:
  %v9 = icmp eq i32 %v5, 0
  br i1 %v9, label %bb3, label %bb4
bb3:
  %v10 = zext i32 %v7 to i64
  %v11 = getelementptr inbounds double, ptr %v27, i64 %v10
  store double %v8, ptr %v11, align 8
  br label %bb4
bb4:
  call void @llvm.nvvm.barrier.cta.sync.aligned.all(i32 0) #0
  br label %bb5
bb5:
  %v13 = icmp eq i32 %v7, 0
  br i1 %v13, label %bb6, label %bb16
bb6:
  %v14 = icmp ult i32 %v5, 8
  %v15 = xor i1 %v14, 1
  br i1 %v15, label %bb8, label %bb7
bb7:
  %v16 = zext i32 %v5 to i64
  %v17 = getelementptr inbounds double, ptr %v27, i64 %v16
  %v18 = load double, ptr %v17, align 8
  br label %bb9
bb8:
  br label %bb9
bb9:
  %v19 = phi double [ %v18, %bb7 ], [ 0.0, %bb8 ]
  %v20 = call double @_f64_as_oxnum_real__Real___shfl_xor(double %v19, i32 4) #0
  br label %bb10
bb10:
  %v21 = call double @_f64_as_std__ops__Add___add(double %v19, double %v20) #0
  br label %bb11
bb11:
  %v22 = call double @_f64_as_oxnum_real__Real___shfl_xor(double %v21, i32 2) #0
  br label %bb12
bb12:
  %v23 = call double @_f64_as_std__ops__Add___add(double %v21, double %v22) #0
  br label %bb13
bb13:
  %v24 = call double @_f64_as_oxnum_real__Real___shfl_xor(double %v23, i32 1) #0
  br label %bb14
bb14:
  %v25 = call double @_f64_as_std__ops__Add___add(double %v23, double %v24) #0
  br label %bb15
bb15:
  br label %bb17
bb16:
  br label %bb17
bb17:
  %v26 = phi double [ %v25, %bb15 ], [ 0.0, %bb16 ]
  ret double %v26
bb18:
  %v27 = addrspacecast ptr addrspace(3) %v3 to ptr
  br label %bb2
}

define void @_RINvNtCsj3fCfUkkUF9_6reduce7kernels4copydEB4_(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4) alwaysinline #0 {
entry:
  %v5 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v6 = insertvalue { ptr, i64 } %v5, i64 %v1, 1
  %v7 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v8 = insertvalue { ptr, i64 } %v7, i64 %v3, 1
  br label %bb0
bb0:
  %v9 = phi { ptr, i64 } [ %v6, %entry ]
  %v10 = phi { ptr, i64 } [ %v8, %entry ]
  %v11 = phi ptr [ %v4, %entry ]
  %v12 = call i64 @_RINvNtNtCsioLGEs9W2cB_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsj3fCfUkkUF9_6reduce(ptr %v11) #0
  br label %bb1
bb1:
  %v13 = icmp ne i64 8, 0
  %v14 = xor i1 %v13, 1
  br i1 %v14, label %bb11, label %bb7
bb2:
  %v15 = extractvalue { ptr } %v33, 0
  %v16 = extractvalue { ptr, i64 } %v9, 1
  %v17 = icmp ult i64 %v12, %v16
  br i1 %v17, label %bb3, label %bb15
bb3:
  br label %bb4
bb4:
  %v18 = extractvalue { ptr, i64 } %v9, 0
  %v19 = getelementptr inbounds double, ptr %v18, i64 %v12
  %v20 = load double, ptr %v19, align 8
  store double %v20, ptr %v15, align 8
  br label %bb6
bb5:
  br label %bb6
bb6:
  ret void
bb7:
  %v21 = icmp eq i64 %v12, 18446744073709551615
  br i1 %v21, label %bb11, label %bb8
bb8:
  %v22 = extractvalue { ptr, i64 } %v10, 1
  %v23 = icmp ult i64 %v12, %v22
  %v24 = xor i1 %v23, 1
  br i1 %v24, label %bb10, label %bb9
bb9:
  %v25 = extractvalue { ptr, i64 } %v10, 0
  %v26 = getelementptr inbounds double, ptr %v25, i64 %v12
  %v27 = insertvalue { ptr } undef, ptr %v26, 0
  %v28 = extractvalue { ptr } %v27, 0
  br label %bb12
bb10:
  br label %bb11
bb11:
  %v29 = inttoptr i64 0 to ptr
  %v30 = insertvalue { ptr } undef, ptr %v29, 0
  %v31 = extractvalue { ptr } %v30, 0
  br label %bb12
bb12:
  %v32 = phi ptr [ %v28, %bb9 ], [ %v31, %bb11 ]
  %v33 = insertvalue { ptr } undef, ptr %v32, 0
  %v34 = extractvalue { ptr } %v33, 0
  %v35 = ptrtoint ptr %v34 to i64
  %v36 = sub i64 %v35, 0
  %v37 = icmp ule i64 %v36, 0
  %v38 = add i64 %v36, 0
  %v39 = select i1 %v37, i64 %v38, i64 1
  %v40 = icmp eq i64 %v39, 1
  br i1 %v40, label %bb2, label %bb13
bb13:
  %v41 = icmp eq i64 %v39, 0
  br i1 %v41, label %bb5, label %bb14
bb14:
  unreachable
bb15:
  call void @llvm.trap() #0
  unreachable
}

define float @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treefEB4_(float %v0, ptr addrspace(3) %v1) #0 {
entry:
  br label %bb0
bb0:
  %v2 = phi float [ %v0, %entry ]
  %v3 = phi ptr addrspace(3) [ %v1, %entry ]
  %v4 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb1
bb1:
  %v5 = and i32 %v4, 31
  %v6 = and i32 5, 31
  %v7 = lshr i32 %v4, %v6
  %v8 = call float @_RINvNtCsj3fCfUkkUF9_6reduce7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treefEB4_(float %v2) #0
  br label %bb18
bb2:
  %v9 = icmp eq i32 %v5, 0
  br i1 %v9, label %bb3, label %bb4
bb3:
  %v10 = zext i32 %v7 to i64
  %v11 = getelementptr inbounds float, ptr %v27, i64 %v10
  store float %v8, ptr %v11, align 4
  br label %bb4
bb4:
  call void @llvm.nvvm.barrier.cta.sync.aligned.all(i32 0) #0
  br label %bb5
bb5:
  %v13 = icmp eq i32 %v7, 0
  br i1 %v13, label %bb6, label %bb16
bb6:
  %v14 = icmp ult i32 %v5, 8
  %v15 = xor i1 %v14, 1
  br i1 %v15, label %bb8, label %bb7
bb7:
  %v16 = zext i32 %v5 to i64
  %v17 = getelementptr inbounds float, ptr %v27, i64 %v16
  %v18 = load float, ptr %v17, align 4
  br label %bb9
bb8:
  br label %bb9
bb9:
  %v19 = phi float [ %v18, %bb7 ], [ 0.0, %bb8 ]
  %v20 = call float @_f32_as_oxnum_real__Real___shfl_xor(float %v19, i32 4) #0
  br label %bb10
bb10:
  %v21 = call float @_f32_as_std__ops__Add___add(float %v19, float %v20) #0
  br label %bb11
bb11:
  %v22 = call float @_f32_as_oxnum_real__Real___shfl_xor(float %v21, i32 2) #0
  br label %bb12
bb12:
  %v23 = call float @_f32_as_std__ops__Add___add(float %v21, float %v22) #0
  br label %bb13
bb13:
  %v24 = call float @_f32_as_oxnum_real__Real___shfl_xor(float %v23, i32 1) #0
  br label %bb14
bb14:
  %v25 = call float @_f32_as_std__ops__Add___add(float %v23, float %v24) #0
  br label %bb15
bb15:
  br label %bb17
bb16:
  br label %bb17
bb17:
  %v26 = phi float [ %v25, %bb15 ], [ 0.0, %bb16 ]
  ret float %v26
bb18:
  %v27 = addrspacecast ptr addrspace(3) %v3 to ptr
  br label %bb2
}

define float @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb0_EB4_(ptr %v0, i64 %v1, ptr %v2, i64 %v3, i32 %v4) #0 {
entry:
  %v5 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v6 = insertvalue { ptr, i64 } %v5, i64 %v1, 1
  %v7 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v8 = insertvalue { ptr, i64 } %v7, i64 %v3, 1
  br label %bb0
bb0:
  %v9 = phi { ptr, i64 } [ %v6, %entry ]
  %v10 = phi { ptr, i64 } [ %v8, %entry ]
  %v11 = phi i32 [ %v4, %entry ]
  %v12 = extractvalue { ptr, i64 } %v9, 1
  %v13 = zext i32 %v11 to i64
  %v14 = mul i64 %v13, 8
  %v15 = add i64 %v14, 8
  %v16 = icmp ule i64 %v15, %v12
  %v17 = xor i1 %v16, 1
  br i1 %v17, label %bb12, label %bb1
bb1:
  br label %bb3
bb2:
  unreachable
bb3:
  br label %bb4
bb4:
  %v18 = phi float [ 0.0, %bb3 ], [ %v33, %bb11 ]
  %v19 = phi i64 [ 0, %bb3 ], [ %v58, %bb11 ]
  %v20 = icmp ult i64 %v19, 8
  %v21 = xor i1 %v20, 1
  br i1 %v21, label %bb23, label %bb22
bb5:
  %v22 = extractvalue { i64, i64 } %v62, 1
  %v23 = add i64 %v14, %v22
  %v24 = icmp ult i64 %v23, %v12
  br i1 %v24, label %bb6, label %bb26
bb6:
  br label %bb8
bb7:
  br label %bb21
bb8:
  %v25 = extractvalue { ptr, i64 } %v9, 0
  %v26 = getelementptr inbounds float, ptr %v25, i64 %v23
  %v27 = load float, ptr %v26, align 4
  %v28 = extractvalue { ptr, i64 } %v10, 1
  %v29 = icmp ult i64 %v23, %v28
  br i1 %v29, label %bb9, label %bb27
bb9:
  br label %bb10
bb10:
  %v30 = extractvalue { ptr, i64 } %v10, 0
  %v31 = getelementptr inbounds float, ptr %v30, i64 %v23
  %v32 = load float, ptr %v31, align 4
  %v33 = call float @_f32_as_oxnum_real__Real___mul_add(float %v27, float %v32, float %v18) #0
  br label %bb11
bb11:
  br label %bb4
bb12:
  br label %bb13
bb13:
  %v34 = phi float [ 0.0, %bb12 ], [ %v47, %bb19 ]
  %v35 = phi i64 [ %v14, %bb12 ], [ %v48, %bb19 ]
  %v36 = icmp ult i64 %v35, %v12
  %v37 = xor i1 %v36, 1
  br i1 %v37, label %bb20, label %bb14
bb14:
  %v38 = icmp ult i64 %v35, %v12
  br i1 %v38, label %bb15, label %bb28
bb15:
  br label %bb16
bb16:
  %v39 = extractvalue { ptr, i64 } %v9, 0
  %v40 = getelementptr inbounds float, ptr %v39, i64 %v35
  %v41 = load float, ptr %v40, align 4
  %v42 = extractvalue { ptr, i64 } %v10, 1
  %v43 = icmp ult i64 %v35, %v42
  br i1 %v43, label %bb17, label %bb29
bb17:
  br label %bb18
bb18:
  %v44 = extractvalue { ptr, i64 } %v10, 0
  %v45 = getelementptr inbounds float, ptr %v44, i64 %v35
  %v46 = load float, ptr %v45, align 4
  %v47 = call float @_f32_as_oxnum_real__Real___mul_add(float %v41, float %v46, float %v34) #0
  br label %bb19
bb19:
  %v48 = add i64 %v35, 1
  br label %bb13
bb20:
  br label %bb21
bb21:
  %v49 = phi float [ %v18, %bb7 ], [ %v34, %bb20 ]
  ret float %v49
bb22:
  %v50 = add i64 %v19, 1
  %v51 = insertvalue { i64, i64 } undef, i64 1, 0
  %v52 = insertvalue { i64, i64 } %v51, i64 %v19, 1
  %v53 = extractvalue { i64, i64 } %v52, 0
  %v54 = extractvalue { i64, i64 } %v52, 1
  br label %bb24
bb23:
  %v55 = insertvalue { i64, i64 } undef, i64 0, 0
  %v56 = extractvalue { i64, i64 } %v55, 0
  %v57 = extractvalue { i64, i64 } %v55, 1
  br label %bb24
bb24:
  %v58 = phi i64 [ %v50, %bb22 ], [ %v19, %bb23 ]
  %v59 = phi i64 [ %v53, %bb22 ], [ %v56, %bb23 ]
  %v60 = phi i64 [ %v54, %bb22 ], [ %v57, %bb23 ]
  %v61 = insertvalue { i64, i64 } undef, i64 %v59, 0
  %v62 = insertvalue { i64, i64 } %v61, i64 %v60, 1
  %v63 = extractvalue { i64, i64 } %v62, 0
  %v64 = bitcast i64 %v63 to i64
  %v65 = icmp eq i64 %v64, 0
  br i1 %v65, label %bb7, label %bb25
bb25:
  %v66 = icmp eq i64 %v64, 1
  br i1 %v66, label %bb5, label %bb2
bb26:
  call void @llvm.trap() #0
  unreachable
bb27:
  call void @llvm.trap() #0
  unreachable
bb28:
  call void @llvm.trap() #0
  unreachable
bb29:
  call void @llvm.trap() #0
  unreachable
}

define double @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb1_EB4_(ptr %v0, i64 %v1, ptr %v2, i64 %v3, i32 %v4) #0 {
entry:
  %v5 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v6 = insertvalue { ptr, i64 } %v5, i64 %v1, 1
  %v7 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v8 = insertvalue { ptr, i64 } %v7, i64 %v3, 1
  br label %bb0
bb0:
  %v9 = phi { ptr, i64 } [ %v6, %entry ]
  %v10 = phi { ptr, i64 } [ %v8, %entry ]
  %v11 = phi i32 [ %v4, %entry ]
  %v12 = extractvalue { ptr, i64 } %v9, 1
  %v13 = zext i32 %v11 to i64
  %v14 = mul i64 %v13, 8
  %v15 = add i64 %v14, 8
  %v16 = icmp ule i64 %v15, %v12
  %v17 = xor i1 %v16, 1
  br i1 %v17, label %bb8, label %bb1
bb1:
  br label %bb2
bb2:
  br label %bb3
bb3:
  %v18 = phi double [ 0.0, %bb2 ], [ %v33, %bb7 ]
  %v19 = phi i64 [ 0, %bb2 ], [ %v58, %bb7 ]
  %v20 = icmp ult i64 %v19, 8
  %v21 = xor i1 %v20, 1
  br i1 %v21, label %bb19, label %bb18
bb4:
  unreachable
bb5:
  %v22 = extractvalue { i64, i64 } %v62, 1
  %v23 = add i64 %v14, %v22
  %v24 = icmp ult i64 %v23, %v12
  %v25 = extractvalue { ptr, i64 } %v9, 0
  %v26 = getelementptr inbounds double, ptr %v25, i64 %v23
  %v27 = load double, ptr %v26, align 8
  %v28 = extractvalue { ptr, i64 } %v10, 1
  %v29 = icmp ult i64 %v23, %v28
  %v30 = extractvalue { ptr, i64 } %v10, 0
  %v31 = getelementptr inbounds double, ptr %v30, i64 %v23
  %v32 = load double, ptr %v31, align 8
  %v33 = call double @_f64_as_oxnum_real__Real___mul_add(double %v27, double %v32, double %v18) #0
  br label %bb7
bb6:
  br label %bb17
bb7:
  br label %bb3
bb8:
  br label %bb9
bb9:
  %v34 = phi double [ 0.0, %bb8 ], [ %v47, %bb15 ]
  %v35 = phi i64 [ %v14, %bb8 ], [ %v48, %bb15 ]
  %v36 = icmp ult i64 %v35, %v12
  %v37 = xor i1 %v36, 1
  br i1 %v37, label %bb16, label %bb10
bb10:
  %v38 = icmp ult i64 %v35, %v12
  br i1 %v38, label %bb11, label %bb22
bb11:
  br label %bb12
bb12:
  %v39 = extractvalue { ptr, i64 } %v9, 0
  %v40 = getelementptr inbounds double, ptr %v39, i64 %v35
  %v41 = load double, ptr %v40, align 8
  %v42 = extractvalue { ptr, i64 } %v10, 1
  %v43 = icmp ult i64 %v35, %v42
  br i1 %v43, label %bb13, label %bb23
bb13:
  br label %bb14
bb14:
  %v44 = extractvalue { ptr, i64 } %v10, 0
  %v45 = getelementptr inbounds double, ptr %v44, i64 %v35
  %v46 = load double, ptr %v45, align 8
  %v47 = call double @_f64_as_oxnum_real__Real___mul_add(double %v41, double %v46, double %v34) #0
  br label %bb15
bb15:
  %v48 = add i64 %v35, 1
  br label %bb9
bb16:
  br label %bb17
bb17:
  %v49 = phi double [ %v18, %bb6 ], [ %v34, %bb16 ]
  ret double %v49
bb18:
  %v50 = add i64 %v19, 1
  %v51 = insertvalue { i64, i64 } undef, i64 1, 0
  %v52 = insertvalue { i64, i64 } %v51, i64 %v19, 1
  %v53 = extractvalue { i64, i64 } %v52, 0
  %v54 = extractvalue { i64, i64 } %v52, 1
  br label %bb20
bb19:
  %v55 = insertvalue { i64, i64 } undef, i64 0, 0
  %v56 = extractvalue { i64, i64 } %v55, 0
  %v57 = extractvalue { i64, i64 } %v55, 1
  br label %bb20
bb20:
  %v58 = phi i64 [ %v50, %bb18 ], [ %v19, %bb19 ]
  %v59 = phi i64 [ %v53, %bb18 ], [ %v56, %bb19 ]
  %v60 = phi i64 [ %v54, %bb18 ], [ %v57, %bb19 ]
  %v61 = insertvalue { i64, i64 } undef, i64 %v59, 0
  %v62 = insertvalue { i64, i64 } %v61, i64 %v60, 1
  %v63 = extractvalue { i64, i64 } %v62, 0
  %v64 = bitcast i64 %v63 to i64
  %v65 = icmp eq i64 %v64, 0
  br i1 %v65, label %bb6, label %bb21
bb21:
  %v66 = icmp eq i64 %v64, 1
  br i1 %v66, label %bb5, label %bb4
bb22:
  call void @llvm.trap() #0
  unreachable
bb23:
  call void @llvm.trap() #0
  unreachable
}

define float @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb1_EB4_(ptr %v0, i64 %v1, ptr %v2, i64 %v3, i32 %v4) #0 {
entry:
  %v5 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v6 = insertvalue { ptr, i64 } %v5, i64 %v1, 1
  %v7 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v8 = insertvalue { ptr, i64 } %v7, i64 %v3, 1
  br label %bb0
bb0:
  %v9 = phi { ptr, i64 } [ %v6, %entry ]
  %v10 = phi { ptr, i64 } [ %v8, %entry ]
  %v11 = phi i32 [ %v4, %entry ]
  %v12 = extractvalue { ptr, i64 } %v9, 1
  %v13 = zext i32 %v11 to i64
  %v14 = mul i64 %v13, 8
  %v15 = add i64 %v14, 8
  %v16 = icmp ule i64 %v15, %v12
  %v17 = xor i1 %v16, 1
  br i1 %v17, label %bb8, label %bb1
bb1:
  br label %bb2
bb2:
  br label %bb3
bb3:
  %v18 = phi float [ 0.0, %bb2 ], [ %v33, %bb7 ]
  %v19 = phi i64 [ 0, %bb2 ], [ %v58, %bb7 ]
  %v20 = icmp ult i64 %v19, 8
  %v21 = xor i1 %v20, 1
  br i1 %v21, label %bb19, label %bb18
bb4:
  unreachable
bb5:
  %v22 = extractvalue { i64, i64 } %v62, 1
  %v23 = add i64 %v14, %v22
  %v24 = icmp ult i64 %v23, %v12
  %v25 = extractvalue { ptr, i64 } %v9, 0
  %v26 = getelementptr inbounds float, ptr %v25, i64 %v23
  %v27 = load float, ptr %v26, align 4
  %v28 = extractvalue { ptr, i64 } %v10, 1
  %v29 = icmp ult i64 %v23, %v28
  %v30 = extractvalue { ptr, i64 } %v10, 0
  %v31 = getelementptr inbounds float, ptr %v30, i64 %v23
  %v32 = load float, ptr %v31, align 4
  %v33 = call float @_f32_as_oxnum_real__Real___mul_add(float %v27, float %v32, float %v18) #0
  br label %bb7
bb6:
  br label %bb17
bb7:
  br label %bb3
bb8:
  br label %bb9
bb9:
  %v34 = phi float [ 0.0, %bb8 ], [ %v47, %bb15 ]
  %v35 = phi i64 [ %v14, %bb8 ], [ %v48, %bb15 ]
  %v36 = icmp ult i64 %v35, %v12
  %v37 = xor i1 %v36, 1
  br i1 %v37, label %bb16, label %bb10
bb10:
  %v38 = icmp ult i64 %v35, %v12
  br i1 %v38, label %bb11, label %bb22
bb11:
  br label %bb12
bb12:
  %v39 = extractvalue { ptr, i64 } %v9, 0
  %v40 = getelementptr inbounds float, ptr %v39, i64 %v35
  %v41 = load float, ptr %v40, align 4
  %v42 = extractvalue { ptr, i64 } %v10, 1
  %v43 = icmp ult i64 %v35, %v42
  br i1 %v43, label %bb13, label %bb23
bb13:
  br label %bb14
bb14:
  %v44 = extractvalue { ptr, i64 } %v10, 0
  %v45 = getelementptr inbounds float, ptr %v44, i64 %v35
  %v46 = load float, ptr %v45, align 4
  %v47 = call float @_f32_as_oxnum_real__Real___mul_add(float %v41, float %v46, float %v34) #0
  br label %bb15
bb15:
  %v48 = add i64 %v35, 1
  br label %bb9
bb16:
  br label %bb17
bb17:
  %v49 = phi float [ %v18, %bb6 ], [ %v34, %bb16 ]
  ret float %v49
bb18:
  %v50 = add i64 %v19, 1
  %v51 = insertvalue { i64, i64 } undef, i64 1, 0
  %v52 = insertvalue { i64, i64 } %v51, i64 %v19, 1
  %v53 = extractvalue { i64, i64 } %v52, 0
  %v54 = extractvalue { i64, i64 } %v52, 1
  br label %bb20
bb19:
  %v55 = insertvalue { i64, i64 } undef, i64 0, 0
  %v56 = extractvalue { i64, i64 } %v55, 0
  %v57 = extractvalue { i64, i64 } %v55, 1
  br label %bb20
bb20:
  %v58 = phi i64 [ %v50, %bb18 ], [ %v19, %bb19 ]
  %v59 = phi i64 [ %v53, %bb18 ], [ %v56, %bb19 ]
  %v60 = phi i64 [ %v54, %bb18 ], [ %v57, %bb19 ]
  %v61 = insertvalue { i64, i64 } undef, i64 %v59, 0
  %v62 = insertvalue { i64, i64 } %v61, i64 %v60, 1
  %v63 = extractvalue { i64, i64 } %v62, 0
  %v64 = bitcast i64 %v63 to i64
  %v65 = icmp eq i64 %v64, 0
  br i1 %v65, label %bb6, label %bb21
bb21:
  %v66 = icmp eq i64 %v64, 1
  br i1 %v66, label %bb5, label %bb4
bb22:
  call void @llvm.trap() #0
  unreachable
bb23:
  call void @llvm.trap() #0
  unreachable
}

define void @_RINvNtCsj3fCfUkkUF9_6reduce7kernels4copyfEB4_(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4) alwaysinline #0 {
entry:
  %v5 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v6 = insertvalue { ptr, i64 } %v5, i64 %v1, 1
  %v7 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v8 = insertvalue { ptr, i64 } %v7, i64 %v3, 1
  br label %bb0
bb0:
  %v9 = phi { ptr, i64 } [ %v6, %entry ]
  %v10 = phi { ptr, i64 } [ %v8, %entry ]
  %v11 = phi ptr [ %v4, %entry ]
  %v12 = call i64 @_RINvNtNtCsioLGEs9W2cB_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsj3fCfUkkUF9_6reduce(ptr %v11) #0
  br label %bb1
bb1:
  %v13 = icmp ne i64 4, 0
  %v14 = xor i1 %v13, 1
  br i1 %v14, label %bb11, label %bb7
bb2:
  %v15 = extractvalue { ptr } %v33, 0
  %v16 = extractvalue { ptr, i64 } %v9, 1
  %v17 = icmp ult i64 %v12, %v16
  br i1 %v17, label %bb3, label %bb15
bb3:
  br label %bb4
bb4:
  %v18 = extractvalue { ptr, i64 } %v9, 0
  %v19 = getelementptr inbounds float, ptr %v18, i64 %v12
  %v20 = load float, ptr %v19, align 4
  store float %v20, ptr %v15, align 4
  br label %bb6
bb5:
  br label %bb6
bb6:
  ret void
bb7:
  %v21 = icmp eq i64 %v12, 18446744073709551615
  br i1 %v21, label %bb11, label %bb8
bb8:
  %v22 = extractvalue { ptr, i64 } %v10, 1
  %v23 = icmp ult i64 %v12, %v22
  %v24 = xor i1 %v23, 1
  br i1 %v24, label %bb10, label %bb9
bb9:
  %v25 = extractvalue { ptr, i64 } %v10, 0
  %v26 = getelementptr inbounds float, ptr %v25, i64 %v12
  %v27 = insertvalue { ptr } undef, ptr %v26, 0
  %v28 = extractvalue { ptr } %v27, 0
  br label %bb12
bb10:
  br label %bb11
bb11:
  %v29 = inttoptr i64 0 to ptr
  %v30 = insertvalue { ptr } undef, ptr %v29, 0
  %v31 = extractvalue { ptr } %v30, 0
  br label %bb12
bb12:
  %v32 = phi ptr [ %v28, %bb9 ], [ %v31, %bb11 ]
  %v33 = insertvalue { ptr } undef, ptr %v32, 0
  %v34 = extractvalue { ptr } %v33, 0
  %v35 = ptrtoint ptr %v34 to i64
  %v36 = sub i64 %v35, 0
  %v37 = icmp ule i64 %v36, 0
  %v38 = add i64 %v36, 0
  %v39 = select i1 %v37, i64 %v38, i64 1
  %v40 = icmp eq i64 %v39, 1
  br i1 %v40, label %bb2, label %bb13
bb13:
  %v41 = icmp eq i64 %v39, 0
  br i1 %v41, label %bb5, label %bb14
bb14:
  unreachable
bb15:
  call void @llvm.trap() #0
  unreachable
}

declare double @__nv_fma(double, double, double)

define double @_f64_as_oxnum_real__Real___mul_add(double %v0, double %v1, double %v2) alwaysinline #0 {
entry:
  br label %bb0
bb0:
  %v3 = phi double [ %v0, %entry ]
  %v4 = phi double [ %v1, %entry ]
  %v5 = phi double [ %v2, %entry ]
  %v6 = call double @__nv_fma(double %v3, double %v4, double %v5) #0
  br label %bb1
bb1:
  ret double %v6
}

define double @_RINvNtCsj3fCfUkkUF9_6reduce7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treedEB4_(double %v0) #0 {
entry:
  br label %bb0
bb0:
  %v1 = phi double [ %v0, %entry ]
  %v2 = call double @_f64_as_oxnum_real__Real___shfl_xor(double %v1, i32 16) #0
  br label %bb1
bb1:
  %v3 = call double @_f64_as_std__ops__Add___add(double %v1, double %v2) #0
  br label %bb2
bb2:
  %v4 = call double @_f64_as_oxnum_real__Real___shfl_xor(double %v3, i32 8) #0
  br label %bb3
bb3:
  %v5 = call double @_f64_as_std__ops__Add___add(double %v3, double %v4) #0
  br label %bb4
bb4:
  %v6 = call double @_f64_as_oxnum_real__Real___shfl_xor(double %v5, i32 4) #0
  br label %bb5
bb5:
  %v7 = call double @_f64_as_std__ops__Add___add(double %v5, double %v6) #0
  br label %bb6
bb6:
  %v8 = call double @_f64_as_oxnum_real__Real___shfl_xor(double %v7, i32 2) #0
  br label %bb7
bb7:
  %v9 = call double @_f64_as_std__ops__Add___add(double %v7, double %v8) #0
  br label %bb8
bb8:
  %v10 = call double @_f64_as_oxnum_real__Real___shfl_xor(double %v9, i32 1) #0
  br label %bb9
bb9:
  %v11 = call double @_f64_as_std__ops__Add___add(double %v9, double %v10) #0
  br label %bb10
bb10:
  ret double %v11
}

define double @_f64_as_oxnum_real__Real___shfl_xor(double %v0, i32 %v1) alwaysinline #0 {
entry:
  br label %bb0
bb0:
  %v2 = phi double [ %v0, %entry ]
  %v3 = phi i32 [ %v1, %entry ]
  %v4 = bitcast double %v2 to i64
  %v5 = call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4, i32 %v3, i32 4294967295) #0
  br label %bb1
bb1:
  %v6 = bitcast i64 %v5 to double
  ret double %v6
}

define double @_f64_as_std__ops__Add___add(double %v0, double %v1) inlinehint #0 {
entry:
  br label %bb0
bb0:
  %v2 = phi double [ %v0, %entry ]
  %v3 = phi double [ %v1, %entry ]
  %v4 = fadd contract double %v2, %v3
  ret double %v4
}

define i64 @_RINvNtNtCsioLGEs9W2cB_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsj3fCfUkkUF9_6reduce(ptr %v0) alwaysinline #0 {
entry:
  br label %bb0
bb0:
  %v1 = phi ptr [ %v0, %entry ]
  %v2 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb1
bb1:
  %v3 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb2
bb2:
  %v4 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb7
bb3:
  %v5 = xor i1 %v20, 1
  br i1 %v5, label %bb5, label %bb4
bb4:
  %v6 = icmp ne i64 %v19, 18446744073709551615
  br label %bb6
bb5:
  br label %bb6
bb6:
  %v7 = phi i1 [ %v6, %bb4 ], [ 0, %bb5 ]
  %v8 = xor i1 %v7, 1
  br i1 %v8, label %bb14, label %bb13
bb7:
  %v9 = zext i32 %v2 to i64
  %v10 = zext i32 %v3 to i64
  %v11 = zext i32 %v4 to i64
  %v12 = icmp eq i64 %v10, 0
  br i1 %v12, label %bb10, label %bb8
bb8:
  %v13 = sub i64 18446744073709551615, %v11
  %v14 = udiv i64 %v13, %v10
  %v15 = icmp ugt i64 %v9, %v14
  %v16 = xor i1 %v15, 1
  br i1 %v16, label %bb11, label %bb9
bb9:
  br label %bb10
bb10:
  br label %bb12
bb11:
  %v17 = mul i64 %v9, %v10
  %v18 = add i64 %v17, %v11
  br label %bb12
bb12:
  %v19 = phi i64 [ 18446744073709551615, %bb10 ], [ %v18, %bb11 ]
  %v20 = call i1 @_RINvNtNtCsioLGEs9W2cB_11cuda_device6thread10___internal22one_dimensional_launchNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsj3fCfUkkUF9_6reduce(ptr %v1) #0
  br label %bb3
bb13:
  %v21 = icmp eq i64 %v19, 18446744073709551615
  br i1 %v21, label %bb14, label %bb15
bb14:
  br label %bb15
bb15:
  %v22 = phi i64 [ %v19, %bb13 ], [ 18446744073709551615, %bb14 ]
  ret i64 %v22
}

define float @_RINvNtCsj3fCfUkkUF9_6reduce7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treefEB4_(float %v0) #0 {
entry:
  br label %bb0
bb0:
  %v1 = phi float [ %v0, %entry ]
  %v2 = call float @_f32_as_oxnum_real__Real___shfl_xor(float %v1, i32 16) #0
  br label %bb1
bb1:
  %v3 = call float @_f32_as_std__ops__Add___add(float %v1, float %v2) #0
  br label %bb2
bb2:
  %v4 = call float @_f32_as_oxnum_real__Real___shfl_xor(float %v3, i32 8) #0
  br label %bb3
bb3:
  %v5 = call float @_f32_as_std__ops__Add___add(float %v3, float %v4) #0
  br label %bb4
bb4:
  %v6 = call float @_f32_as_oxnum_real__Real___shfl_xor(float %v5, i32 4) #0
  br label %bb5
bb5:
  %v7 = call float @_f32_as_std__ops__Add___add(float %v5, float %v6) #0
  br label %bb6
bb6:
  %v8 = call float @_f32_as_oxnum_real__Real___shfl_xor(float %v7, i32 2) #0
  br label %bb7
bb7:
  %v9 = call float @_f32_as_std__ops__Add___add(float %v7, float %v8) #0
  br label %bb8
bb8:
  %v10 = call float @_f32_as_oxnum_real__Real___shfl_xor(float %v9, i32 1) #0
  br label %bb9
bb9:
  %v11 = call float @_f32_as_std__ops__Add___add(float %v9, float %v10) #0
  br label %bb10
bb10:
  ret float %v11
}

declare float @llvm.nvvm.shfl.sync.bfly.f32(i32, float, i32, i32) #0

define float @_f32_as_oxnum_real__Real___shfl_xor(float %v0, i32 %v1) alwaysinline #0 {
entry:
  br label %bb0
bb0:
  %v2 = phi float [ %v0, %entry ]
  %v3 = phi i32 [ %v1, %entry ]
  %v4 = call float @llvm.nvvm.shfl.sync.bfly.f32(i32 4294967295, float %v2, i32 %v3, i32 31) #0
  br label %bb1
bb1:
  ret float %v4
}

define float @_f32_as_std__ops__Add___add(float %v0, float %v1) inlinehint #0 {
entry:
  br label %bb0
bb0:
  %v2 = phi float [ %v0, %entry ]
  %v3 = phi float [ %v1, %entry ]
  %v4 = fadd contract float %v2, %v3
  ret float %v4
}

declare float @__nv_fmaf(float, float, float)

define float @_f32_as_oxnum_real__Real___mul_add(float %v0, float %v1, float %v2) alwaysinline #0 {
entry:
  br label %bb0
bb0:
  %v3 = phi float [ %v0, %entry ]
  %v4 = phi float [ %v1, %entry ]
  %v5 = phi float [ %v2, %entry ]
  %v6 = call float @__nv_fmaf(float %v3, float %v4, float %v5) #0
  br label %bb1
bb1:
  ret float %v6
}

declare i32 @llvm.nvvm.read.ptx.sreg.ntid.y()
declare i32 @llvm.nvvm.read.ptx.sreg.nctaid.y()
declare i32 @llvm.nvvm.read.ptx.sreg.ntid.z()
declare i32 @llvm.nvvm.read.ptx.sreg.nctaid.z()

define i1 @_RINvNtNtCsioLGEs9W2cB_11cuda_device6thread10___internal22one_dimensional_launchNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsj3fCfUkkUF9_6reduce(ptr %v0) alwaysinline #0 {
entry:
  br label %bb0
bb0:
  %v1 = phi ptr [ %v0, %entry ]
  %v2 = icmp eq i8 0, 1
  %v3 = xor i1 %v2, 1
  br i1 %v3, label %bb2, label %bb1
bb1:
  br label %bb8
bb2:
  %v4 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #0
  br label %bb3
bb3:
  %v5 = icmp eq i32 %v4, 1
  br i1 %v5, label %bb4, label %bb5
bb4:
  %v6 = call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #0
  br label %bb6
bb5:
  br label %bb7
bb6:
  %v7 = icmp eq i32 %v6, 1
  br label %bb7
bb7:
  %v8 = phi i1 [ 0, %bb5 ], [ %v7, %bb6 ]
  br label %bb8
bb8:
  %v9 = phi i1 [ 1, %bb1 ], [ %v8, %bb7 ]
  %v10 = xor i1 %v2, 1
  br i1 %v10, label %bb9, label %bb10
bb9:
  %v11 = icmp eq i8 0, 2
  %v12 = xor i1 %v11, 1
  br i1 %v12, label %bb11, label %bb10
bb10:
  br label %bb17
bb11:
  %v13 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #0
  br label %bb12
bb12:
  %v14 = icmp eq i32 %v13, 1
  br i1 %v14, label %bb13, label %bb14
bb13:
  %v15 = call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #0
  br label %bb15
bb14:
  br label %bb16
bb15:
  %v16 = icmp eq i32 %v15, 1
  br label %bb16
bb16:
  %v17 = phi i1 [ 0, %bb14 ], [ %v16, %bb15 ]
  br label %bb17
bb17:
  %v18 = phi i1 [ 1, %bb10 ], [ %v17, %bb16 ]
  %v19 = xor i1 %v9, 1
  br i1 %v19, label %bb19, label %bb18
bb18:
  br label %bb20
bb19:
  br label %bb20
bb20:
  %v20 = phi i1 [ %v18, %bb18 ], [ 0, %bb19 ]
  ret i1 %v20
}


@llvm.used = appending global [18 x ptr] [ptr @_RINvNtCsj3fCfUkkUF9_6reduce7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treedEB4_, ptr @_RINvNtCsj3fCfUkkUF9_6reduce7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treefEB4_, ptr @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treedEB4_, ptr @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_block_treefEB4_, ptr @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb0_EB4_, ptr @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotdKb1_EB4_, ptr @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb0_EB4_, ptr @_RINvNtCsj3fCfUkkUF9_6reduce7kernels59cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_thread_dotfKb1_EB4_, ptr @copy_TID_874f86149285a0dc63554178c7340dfa, ptr @copy_TID_d104e572242ff56879addea7a2c0f3b0, ptr @dot_atomic_f32, ptr @dot_atomic_f64, ptr @dot_partials_f32, ptr @dot_partials_f64, ptr @dot_partials_unchecked_f32, ptr @dot_partials_unchecked_f64, ptr @sum_partials_f32, ptr @sum_partials_f64], section "llvm.metadata"

attributes #0 = { convergent }

!0 = !{ptr @dot_partials_f64, !"reqntidx", i32 256}
!1 = !{ptr @dot_partials_f64, !"reqntidy", i32 1}
!2 = !{ptr @dot_partials_f64, !"reqntidz", i32 1}
!3 = !{ptr @sum_partials_f32, !"reqntidx", i32 256}
!4 = !{ptr @sum_partials_f32, !"reqntidy", i32 1}
!5 = !{ptr @sum_partials_f32, !"reqntidz", i32 1}
!6 = !{ptr @dot_partials_f32, !"reqntidx", i32 256}
!7 = !{ptr @dot_partials_f32, !"reqntidy", i32 1}
!8 = !{ptr @dot_partials_f32, !"reqntidz", i32 1}
!9 = !{ptr @dot_atomic_f64, !"reqntidx", i32 256}
!10 = !{ptr @dot_atomic_f64, !"reqntidy", i32 1}
!11 = !{ptr @dot_atomic_f64, !"reqntidz", i32 1}
!12 = !{ptr @dot_partials_unchecked_f64, !"reqntidx", i32 256}
!13 = !{ptr @dot_partials_unchecked_f64, !"reqntidy", i32 1}
!14 = !{ptr @dot_partials_unchecked_f64, !"reqntidz", i32 1}
!15 = !{ptr @dot_partials_unchecked_f32, !"reqntidx", i32 256}
!16 = !{ptr @dot_partials_unchecked_f32, !"reqntidy", i32 1}
!17 = !{ptr @dot_partials_unchecked_f32, !"reqntidz", i32 1}
!18 = !{ptr @dot_atomic_f32, !"reqntidx", i32 256}
!19 = !{ptr @dot_atomic_f32, !"reqntidy", i32 1}
!20 = !{ptr @dot_atomic_f32, !"reqntidz", i32 1}
!21 = !{ptr @sum_partials_f64, !"reqntidx", i32 256}
!22 = !{ptr @sum_partials_f64, !"reqntidy", i32 1}
!23 = !{ptr @sum_partials_f64, !"reqntidz", i32 1}
!nvvm.annotations = !{!0, !1, !2, !3, !4, !5, !6, !7, !8, !9, !10, !11, !12, !13, !14, !15, !16, !17, !18, !19, !20, !21, !22, !23}
