; ModuleID = 'builtin.module'
source_filename = "heat"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"

define ptx_kernel void @spmv_csr_TID_47d25e19e5df3ee8d78bfea55c199b3b(ptr nonnull align 4 noalias %v0, i64 %v1, ptr nonnull align 4 noalias %v2, i64 %v3, ptr nonnull align 8 noalias %v4, i64 %v5, ptr nonnull align 8 noalias %v6, i64 %v7, ptr %v8, i64 %v9) #0 {
entry:
  %v10 = alloca {  }, align 1
  %v11 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v12 = insertvalue { ptr, i64 } %v11, i64 %v1, 1
  %v13 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v14 = insertvalue { ptr, i64 } %v13, i64 %v3, 1
  %v15 = insertvalue { ptr, i64 } undef, ptr %v4, 0
  %v16 = insertvalue { ptr, i64 } %v15, i64 %v5, 1
  %v17 = insertvalue { ptr, i64 } undef, ptr %v6, 0
  %v18 = insertvalue { ptr, i64 } %v17, i64 %v7, 1
  %v19 = insertvalue { ptr, i64 } undef, ptr %v8, 0
  %v20 = insertvalue { ptr, i64 } %v19, i64 %v9, 1
  br label %bb0
bb0:
  %v21 = phi { ptr, i64 } [ %v12, %entry ]
  %v22 = phi { ptr, i64 } [ %v14, %entry ]
  %v23 = phi { ptr, i64 } [ %v16, %entry ]
  %v24 = phi { ptr, i64 } [ %v18, %entry ]
  %v25 = phi { ptr, i64 } [ %v20, %entry ]
  %v26 = extractvalue { ptr, i64 } %v21, 0
  %v27 = extractvalue { ptr, i64 } %v21, 1
  %v28 = extractvalue { ptr, i64 } %v22, 0
  %v29 = extractvalue { ptr, i64 } %v22, 1
  %v30 = extractvalue { ptr, i64 } %v23, 0
  %v31 = extractvalue { ptr, i64 } %v23, 1
  %v32 = extractvalue { ptr, i64 } %v24, 0
  %v33 = extractvalue { ptr, i64 } %v24, 1
  %v34 = extractvalue { ptr, i64 } %v25, 0
  %v35 = extractvalue { ptr, i64 } %v25, 1
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrdECsjJxdVtOJuFJ_4heat(ptr %v26, i64 %v27, ptr %v28, i64 %v29, ptr %v30, i64 %v31, ptr %v32, i64 %v33, ptr %v34, i64 %v35, ptr %v10) #0
  br label %bb1
bb1:
  ret void
}

define ptx_kernel void @laplace5_TID_8b4bc57cb81f2c45b4d2dd28736e2ff2(i32 %v0, float %v1, ptr nonnull align 4 noalias %v2, i64 %v3, ptr %v4, i64 %v5, i32 %v6) #0 {
entry:
  %v7 = alloca {  }, align 1
  %v8 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v9 = insertvalue { ptr, i64 } %v8, i64 %v3, 1
  %v10 = insertvalue { ptr, i64, i32 } undef, ptr %v4, 0
  %v11 = insertvalue { ptr, i64, i32 } %v10, i64 %v5, 1
  %v12 = insertvalue { ptr, i64, i32 } %v11, i32 %v6, 2
  br label %bb0
bb0:
  %v13 = phi i32 [ %v0, %entry ]
  %v14 = phi float [ %v1, %entry ]
  %v15 = phi { ptr, i64 } [ %v9, %entry ]
  %v16 = phi { ptr, i64, i32 } [ %v12, %entry ]
  %v17 = extractvalue { ptr, i64 } %v15, 0
  %v18 = extractvalue { ptr, i64 } %v15, 1
  %v19 = extractvalue { ptr, i64, i32 } %v16, 0
  %v20 = extractvalue { ptr, i64, i32 } %v16, 1
  %v21 = extractvalue { ptr, i64, i32 } %v16, 2
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5fECsjJxdVtOJuFJ_4heat(i32 %v13, float %v14, ptr %v17, i64 %v18, ptr %v19, i64 %v20, i32 %v21, ptr %v7) #0
  br label %bb1
bb1:
  ret void
}

define ptx_kernel void @laplace5_unchecked_TID_b6a58728f4dc245f5f2f9bb9bc75b5b4(i32 %v0, float %v1, ptr nonnull align 4 noalias %v2, i64 %v3, ptr %v4, i64 %v5, i32 %v6) #0 {
entry:
  %v7 = alloca {  }, align 1
  %v8 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v9 = insertvalue { ptr, i64 } %v8, i64 %v3, 1
  %v10 = insertvalue { ptr, i64, i32 } undef, ptr %v4, 0
  %v11 = insertvalue { ptr, i64, i32 } %v10, i64 %v5, 1
  %v12 = insertvalue { ptr, i64, i32 } %v11, i32 %v6, 2
  br label %bb0
bb0:
  %v13 = phi i32 [ %v0, %entry ]
  %v14 = phi float [ %v1, %entry ]
  %v15 = phi { ptr, i64 } [ %v9, %entry ]
  %v16 = phi { ptr, i64, i32 } [ %v12, %entry ]
  %v17 = extractvalue { ptr, i64 } %v15, 0
  %v18 = extractvalue { ptr, i64 } %v15, 1
  %v19 = extractvalue { ptr, i64, i32 } %v16, 0
  %v20 = extractvalue { ptr, i64, i32 } %v16, 1
  %v21 = extractvalue { ptr, i64, i32 } %v16, 2
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckedfECsjJxdVtOJuFJ_4heat(i32 %v13, float %v14, ptr %v17, i64 %v18, ptr %v19, i64 %v20, i32 %v21, ptr %v7) #0
  br label %bb1
bb1:
  ret void
}

define ptx_kernel void @axpy_TID_f4f35e72a208196f784432629df34d58(float %v0, ptr nonnull align 4 noalias %v1, i64 %v2, ptr %v3, i64 %v4) #0 {
entry:
  %v5 = alloca {  }, align 1
  %v6 = insertvalue { ptr, i64 } undef, ptr %v1, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v2, 1
  %v8 = insertvalue { ptr, i64 } undef, ptr %v3, 0
  %v9 = insertvalue { ptr, i64 } %v8, i64 %v4, 1
  br label %bb0
bb0:
  %v10 = phi float [ %v0, %entry ]
  %v11 = phi { ptr, i64 } [ %v7, %entry ]
  %v12 = phi { ptr, i64 } [ %v9, %entry ]
  %v13 = extractvalue { ptr, i64 } %v11, 0
  %v14 = extractvalue { ptr, i64 } %v11, 1
  %v15 = extractvalue { ptr, i64 } %v12, 0
  %v16 = extractvalue { ptr, i64 } %v12, 1
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpyfECsjJxdVtOJuFJ_4heat(float %v10, ptr %v13, i64 %v14, ptr %v15, i64 %v16, ptr %v5) #0
  br label %bb1
bb1:
  ret void
}

define ptx_kernel void @laplace5_unchecked_TID_3bc56ccfd68b89df9ecaae4e1da24627(i32 %v0, double %v1, ptr nonnull align 8 noalias %v2, i64 %v3, ptr %v4, i64 %v5, i32 %v6) #0 {
entry:
  %v7 = alloca {  }, align 1
  %v8 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v9 = insertvalue { ptr, i64 } %v8, i64 %v3, 1
  %v10 = insertvalue { ptr, i64, i32 } undef, ptr %v4, 0
  %v11 = insertvalue { ptr, i64, i32 } %v10, i64 %v5, 1
  %v12 = insertvalue { ptr, i64, i32 } %v11, i32 %v6, 2
  br label %bb0
bb0:
  %v13 = phi i32 [ %v0, %entry ]
  %v14 = phi double [ %v1, %entry ]
  %v15 = phi { ptr, i64 } [ %v9, %entry ]
  %v16 = phi { ptr, i64, i32 } [ %v12, %entry ]
  %v17 = extractvalue { ptr, i64 } %v15, 0
  %v18 = extractvalue { ptr, i64 } %v15, 1
  %v19 = extractvalue { ptr, i64, i32 } %v16, 0
  %v20 = extractvalue { ptr, i64, i32 } %v16, 1
  %v21 = extractvalue { ptr, i64, i32 } %v16, 2
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckeddECsjJxdVtOJuFJ_4heat(i32 %v13, double %v14, ptr %v17, i64 %v18, ptr %v19, i64 %v20, i32 %v21, ptr %v7) #0
  br label %bb1
bb1:
  ret void
}

define ptx_kernel void @laplace5_TID_12f0c378c8981ecb4ca1d419eaee3861(i32 %v0, double %v1, ptr nonnull align 8 noalias %v2, i64 %v3, ptr %v4, i64 %v5, i32 %v6) #0 {
entry:
  %v7 = alloca {  }, align 1
  %v8 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v9 = insertvalue { ptr, i64 } %v8, i64 %v3, 1
  %v10 = insertvalue { ptr, i64, i32 } undef, ptr %v4, 0
  %v11 = insertvalue { ptr, i64, i32 } %v10, i64 %v5, 1
  %v12 = insertvalue { ptr, i64, i32 } %v11, i32 %v6, 2
  br label %bb0
bb0:
  %v13 = phi i32 [ %v0, %entry ]
  %v14 = phi double [ %v1, %entry ]
  %v15 = phi { ptr, i64 } [ %v9, %entry ]
  %v16 = phi { ptr, i64, i32 } [ %v12, %entry ]
  %v17 = extractvalue { ptr, i64 } %v15, 0
  %v18 = extractvalue { ptr, i64 } %v15, 1
  %v19 = extractvalue { ptr, i64, i32 } %v16, 0
  %v20 = extractvalue { ptr, i64, i32 } %v16, 1
  %v21 = extractvalue { ptr, i64, i32 } %v16, 2
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5dECsjJxdVtOJuFJ_4heat(i32 %v13, double %v14, ptr %v17, i64 %v18, ptr %v19, i64 %v20, i32 %v21, ptr %v7) #0
  br label %bb1
bb1:
  ret void
}

define ptx_kernel void @spmv_csr_TID_a6b7a18a547f7ab5cfbea819d389bdc0(ptr nonnull align 4 noalias %v0, i64 %v1, ptr nonnull align 4 noalias %v2, i64 %v3, ptr nonnull align 4 noalias %v4, i64 %v5, ptr nonnull align 4 noalias %v6, i64 %v7, ptr %v8, i64 %v9) #0 {
entry:
  %v10 = alloca {  }, align 1
  %v11 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v12 = insertvalue { ptr, i64 } %v11, i64 %v1, 1
  %v13 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v14 = insertvalue { ptr, i64 } %v13, i64 %v3, 1
  %v15 = insertvalue { ptr, i64 } undef, ptr %v4, 0
  %v16 = insertvalue { ptr, i64 } %v15, i64 %v5, 1
  %v17 = insertvalue { ptr, i64 } undef, ptr %v6, 0
  %v18 = insertvalue { ptr, i64 } %v17, i64 %v7, 1
  %v19 = insertvalue { ptr, i64 } undef, ptr %v8, 0
  %v20 = insertvalue { ptr, i64 } %v19, i64 %v9, 1
  br label %bb0
bb0:
  %v21 = phi { ptr, i64 } [ %v12, %entry ]
  %v22 = phi { ptr, i64 } [ %v14, %entry ]
  %v23 = phi { ptr, i64 } [ %v16, %entry ]
  %v24 = phi { ptr, i64 } [ %v18, %entry ]
  %v25 = phi { ptr, i64 } [ %v20, %entry ]
  %v26 = extractvalue { ptr, i64 } %v21, 0
  %v27 = extractvalue { ptr, i64 } %v21, 1
  %v28 = extractvalue { ptr, i64 } %v22, 0
  %v29 = extractvalue { ptr, i64 } %v22, 1
  %v30 = extractvalue { ptr, i64 } %v23, 0
  %v31 = extractvalue { ptr, i64 } %v23, 1
  %v32 = extractvalue { ptr, i64 } %v24, 0
  %v33 = extractvalue { ptr, i64 } %v24, 1
  %v34 = extractvalue { ptr, i64 } %v25, 0
  %v35 = extractvalue { ptr, i64 } %v25, 1
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrfECsjJxdVtOJuFJ_4heat(ptr %v26, i64 %v27, ptr %v28, i64 %v29, ptr %v30, i64 %v31, ptr %v32, i64 %v33, ptr %v34, i64 %v35, ptr %v10) #0
  br label %bb1
bb1:
  ret void
}

define ptx_kernel void @copy_TID_f400e0671c254a85fea60f8f618b7ca9(ptr nonnull align 4 noalias %v0, i64 %v1, ptr %v2, i64 %v3) #0 {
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
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsjJxdVtOJuFJ_4heat(ptr %v11, i64 %v12, ptr %v13, i64 %v14, ptr %v4) #0
  br label %bb1
bb1:
  ret void
}

define ptx_kernel void @axpy_TID_3fc06621bd6818d242ab6ebb348aa2e3(double %v0, ptr nonnull align 8 noalias %v1, i64 %v2, ptr %v3, i64 %v4) #0 {
entry:
  %v5 = alloca {  }, align 1
  %v6 = insertvalue { ptr, i64 } undef, ptr %v1, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v2, 1
  %v8 = insertvalue { ptr, i64 } undef, ptr %v3, 0
  %v9 = insertvalue { ptr, i64 } %v8, i64 %v4, 1
  br label %bb0
bb0:
  %v10 = phi double [ %v0, %entry ]
  %v11 = phi { ptr, i64 } [ %v7, %entry ]
  %v12 = phi { ptr, i64 } [ %v9, %entry ]
  %v13 = extractvalue { ptr, i64 } %v11, 0
  %v14 = extractvalue { ptr, i64 } %v11, 1
  %v15 = extractvalue { ptr, i64 } %v12, 0
  %v16 = extractvalue { ptr, i64 } %v12, 1
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpydECsjJxdVtOJuFJ_4heat(double %v10, ptr %v13, i64 %v14, ptr %v15, i64 %v16, ptr %v5) #0
  br label %bb1
bb1:
  ret void
}

define ptx_kernel void @copy_TID_6bc8b1ae90f394206fd5d246d8f6f54f(ptr nonnull align 8 noalias %v0, i64 %v1, ptr %v2, i64 %v3) #0 {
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
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsjJxdVtOJuFJ_4heat(ptr %v11, i64 %v12, ptr %v13, i64 %v14, ptr %v4) #0
  br label %bb1
bb1:
  ret void
}

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrdECsjJxdVtOJuFJ_4heat(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, ptr %v6, i64 %v7, ptr %v8, i64 %v9, ptr %v10) alwaysinline #0 {
entry:
  %v11 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v12 = insertvalue { ptr, i64 } %v11, i64 %v1, 1
  %v13 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v14 = insertvalue { ptr, i64 } %v13, i64 %v3, 1
  %v15 = insertvalue { ptr, i64 } undef, ptr %v4, 0
  %v16 = insertvalue { ptr, i64 } %v15, i64 %v5, 1
  %v17 = insertvalue { ptr, i64 } undef, ptr %v6, 0
  %v18 = insertvalue { ptr, i64 } %v17, i64 %v7, 1
  %v19 = insertvalue { ptr, i64 } undef, ptr %v8, 0
  %v20 = insertvalue { ptr, i64 } %v19, i64 %v9, 1
  br label %bb0
bb0:
  %v21 = phi { ptr, i64 } [ %v12, %entry ]
  %v22 = phi { ptr, i64 } [ %v14, %entry ]
  %v23 = phi { ptr, i64 } [ %v16, %entry ]
  %v24 = phi { ptr, i64 } [ %v18, %entry ]
  %v25 = phi { ptr, i64 } [ %v20, %entry ]
  %v26 = phi ptr [ %v10, %entry ]
  %v27 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v26) #0
  br label %bb1
bb1:
  %v28 = zext i32 5 to i64
  %v29 = and i64 %v28, 63
  %v30 = lshr i64 %v27, %v29
  %v31 = and i64 %v27, 31
  %v32 = extractvalue { ptr, i64 } %v21, 0
  %v33 = extractvalue { ptr, i64 } %v21, 1
  %v34 = extractvalue { ptr, i64 } %v22, 0
  %v35 = extractvalue { ptr, i64 } %v22, 1
  %v36 = extractvalue { ptr, i64 } %v23, 0
  %v37 = extractvalue { ptr, i64 } %v23, 1
  %v38 = extractvalue { ptr, i64 } %v24, 0
  %v39 = extractvalue { ptr, i64 } %v24, 1
  %v40 = call double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsjJxdVtOJuFJ_4heat(ptr %v32, i64 %v33, ptr %v34, i64 %v35, ptr %v36, i64 %v37, ptr %v38, i64 %v39, i64 %v30, i64 %v31) #0
  br label %bb6
bb2:
  %v41 = extractvalue { ptr, i64 } %v25, 1
  %v42 = icmp ult i64 %v30, %v41
  %v43 = xor i1 %v42, 1
  br i1 %v43, label %bb4, label %bb3
bb3:
  %v44 = extractvalue { ptr, i64 } %v25, 0
  %v45 = getelementptr inbounds double, ptr %v44, i64 %v30
  store double %v46, ptr %v45, align 8
  br label %bb5
bb4:
  br label %bb5
bb5:
  ret void
bb6:
  %v46 = call double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treedEB4_(double %v40) #0
  br label %bb7
bb7:
  %v47 = icmp eq i64 %v31, 0
  br i1 %v47, label %bb2, label %bb5
}

declare i32 @llvm.nvvm.read.ptx.sreg.ctaid.y()
declare i32 @llvm.nvvm.read.ptx.sreg.ntid.y()
declare i32 @llvm.nvvm.read.ptx.sreg.tid.y()
declare i32 @llvm.nvvm.read.ptx.sreg.ctaid.x()
declare i32 @llvm.nvvm.read.ptx.sreg.ntid.x()
declare i32 @llvm.nvvm.read.ptx.sreg.tid.x()

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5fECsjJxdVtOJuFJ_4heat(i32 %v0, float %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, i32 %v6, ptr %v7) alwaysinline #0 {
entry:
  %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_ = alloca { ptr, i64, i32 }, align 8
  %v9 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v10 = insertvalue { ptr, i64 } %v9, i64 %v3, 1
  %v11 = insertvalue { ptr, i64, i32 } undef, ptr %v4, 0
  %v12 = insertvalue { ptr, i64, i32 } %v11, i64 %v5, 1
  %v13 = insertvalue { ptr, i64, i32 } %v12, i32 %v6, 2
  br label %bb0
bb0:
  %v14 = phi i32 [ %v0, %entry ]
  %v15 = phi float [ %v1, %entry ]
  %v16 = phi { ptr, i64 } [ %v10, %entry ]
  %v17 = phi { ptr, i64, i32 } [ %v13, %entry ]
  %v18 = phi ptr [ %v7, %entry ]
  store { ptr, i64, i32 } %v17, ptr %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_, align 8
  %v19 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #0
  br label %bb10
bb1:
  %v20 = extractvalue { i64, i64 } %v54, 0
  %v21 = bitcast i64 %v20 to i64
  %v22 = icmp eq i64 %v21, 1
  br i1 %v22, label %bb3, label %bb2
bb2:
  %v23 = icmp eq i64 %v21, 0
  br i1 %v23, label %bb8, label %bb17
bb3:
  %v24 = extractvalue { i64, i64 } %v54, 1
  %v25 = call { ptr } @_RNvMst_NtCs1tM0sXvAtlX_11cuda_device8disjointINtB5_13DisjointSlicefNtNtB7_6thread14Runtime2DIndexE7get_mutCsjJxdVtOJuFJ_4heat(ptr %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_, i64 %v24) #0
  br label %bb4
bb4:
  %v26 = extractvalue { ptr } %v25, 0
  %v27 = ptrtoint ptr %v26 to i64
  %v28 = sub i64 %v27, 0
  %v29 = icmp ule i64 %v28, 0
  %v30 = add i64 %v28, 0
  %v31 = select i1 %v29, i64 %v30, i64 1
  %v32 = icmp eq i64 %v31, 1
  br i1 %v32, label %bb6, label %bb5
bb5:
  %v33 = icmp eq i64 %v31, 0
  br i1 %v33, label %bb7, label %bb17
bb6:
  %v34 = extractvalue { ptr } %v25, 0
  %v35 = zext i32 %v14 to i64
  %v36 = extractvalue { ptr, i64 } %v16, 0
  %v37 = extractvalue { ptr, i64 } %v16, 1
  %v38 = call float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb0_ECsjJxdVtOJuFJ_4heat(i64 %v35, float %v15, ptr %v36, i64 %v37, i64 %v45, i64 %v53) #0
  br label %bb16
bb7:
  br label %bb8
bb8:
  br label %bb9
bb9:
  ret void
bb10:
  %v39 = zext i32 %v19 to i64
  %v40 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #0
  br label %bb11
bb11:
  %v41 = zext i32 %v40 to i64
  %v42 = mul i64 %v39, %v41
  %v43 = call i32 @llvm.nvvm.read.ptx.sreg.tid.y() #0
  br label %bb12
bb12:
  %v44 = zext i32 %v43 to i64
  %v45 = add i64 %v42, %v44
  %v46 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb13
bb13:
  %v47 = zext i32 %v46 to i64
  %v48 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb14
bb14:
  %v49 = zext i32 %v48 to i64
  %v50 = mul i64 %v47, %v49
  %v51 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb15
bb15:
  %v52 = zext i32 %v51 to i64
  %v53 = add i64 %v50, %v52
  %v54 = call { i64, i64 } @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal16index_2d_runtimefNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v18, ptr %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_) #0
  br label %bb1
bb16:
  store float %v38, ptr %v34, align 4
  br label %bb9
bb17:
  unreachable
}

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckedfECsjJxdVtOJuFJ_4heat(i32 %v0, float %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, i32 %v6, ptr %v7) alwaysinline #0 {
entry:
  %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_ = alloca { ptr, i64, i32 }, align 8
  %v9 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v10 = insertvalue { ptr, i64 } %v9, i64 %v3, 1
  %v11 = insertvalue { ptr, i64, i32 } undef, ptr %v4, 0
  %v12 = insertvalue { ptr, i64, i32 } %v11, i64 %v5, 1
  %v13 = insertvalue { ptr, i64, i32 } %v12, i32 %v6, 2
  br label %bb0
bb0:
  %v14 = phi i32 [ %v0, %entry ]
  %v15 = phi float [ %v1, %entry ]
  %v16 = phi { ptr, i64 } [ %v10, %entry ]
  %v17 = phi { ptr, i64, i32 } [ %v13, %entry ]
  %v18 = phi ptr [ %v7, %entry ]
  store { ptr, i64, i32 } %v17, ptr %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_, align 8
  %v19 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #0
  br label %bb10
bb1:
  %v20 = extractvalue { i64, i64 } %v54, 0
  %v21 = bitcast i64 %v20 to i64
  %v22 = icmp eq i64 %v21, 1
  br i1 %v22, label %bb3, label %bb2
bb2:
  %v23 = icmp eq i64 %v21, 0
  br i1 %v23, label %bb8, label %bb17
bb3:
  %v24 = extractvalue { i64, i64 } %v54, 1
  %v25 = call { ptr } @_RNvMst_NtCs1tM0sXvAtlX_11cuda_device8disjointINtB5_13DisjointSlicefNtNtB7_6thread14Runtime2DIndexE7get_mutCsjJxdVtOJuFJ_4heat(ptr %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_, i64 %v24) #0
  br label %bb4
bb4:
  %v26 = extractvalue { ptr } %v25, 0
  %v27 = ptrtoint ptr %v26 to i64
  %v28 = sub i64 %v27, 0
  %v29 = icmp ule i64 %v28, 0
  %v30 = add i64 %v28, 0
  %v31 = select i1 %v29, i64 %v30, i64 1
  %v32 = icmp eq i64 %v31, 1
  br i1 %v32, label %bb6, label %bb5
bb5:
  %v33 = icmp eq i64 %v31, 0
  br i1 %v33, label %bb7, label %bb17
bb6:
  %v34 = extractvalue { ptr } %v25, 0
  %v35 = zext i32 %v14 to i64
  %v36 = extractvalue { ptr, i64 } %v16, 0
  %v37 = extractvalue { ptr, i64 } %v16, 1
  %v38 = call float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb1_ECsjJxdVtOJuFJ_4heat(i64 %v35, float %v15, ptr %v36, i64 %v37, i64 %v45, i64 %v53) #0
  br label %bb16
bb7:
  br label %bb8
bb8:
  br label %bb9
bb9:
  ret void
bb10:
  %v39 = zext i32 %v19 to i64
  %v40 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #0
  br label %bb11
bb11:
  %v41 = zext i32 %v40 to i64
  %v42 = mul i64 %v39, %v41
  %v43 = call i32 @llvm.nvvm.read.ptx.sreg.tid.y() #0
  br label %bb12
bb12:
  %v44 = zext i32 %v43 to i64
  %v45 = add i64 %v42, %v44
  %v46 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb13
bb13:
  %v47 = zext i32 %v46 to i64
  %v48 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb14
bb14:
  %v49 = zext i32 %v48 to i64
  %v50 = mul i64 %v47, %v49
  %v51 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb15
bb15:
  %v52 = zext i32 %v51 to i64
  %v53 = add i64 %v50, %v52
  %v54 = call { i64, i64 } @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal16index_2d_runtimefNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v18, ptr %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_) #0
  br label %bb1
bb16:
  store float %v38, ptr %v34, align 4
  br label %bb9
bb17:
  unreachable
}

declare void @llvm.trap()

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpyfECsjJxdVtOJuFJ_4heat(float %v0, ptr %v1, i64 %v2, ptr %v3, i64 %v4, ptr %v5) alwaysinline #0 {
entry:
  %v6 = insertvalue { ptr, i64 } undef, ptr %v1, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v2, 1
  %v8 = insertvalue { ptr, i64 } undef, ptr %v3, 0
  %v9 = insertvalue { ptr, i64 } %v8, i64 %v4, 1
  br label %bb0
bb0:
  %v10 = phi float [ %v0, %entry ]
  %v11 = phi { ptr, i64 } [ %v7, %entry ]
  %v12 = phi { ptr, i64 } [ %v9, %entry ]
  %v13 = phi ptr [ %v5, %entry ]
  %v14 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v13) #0
  br label %bb1
bb1:
  %v15 = icmp ne i64 4, 0
  %v16 = xor i1 %v15, 1
  br i1 %v16, label %bb12, label %bb8
bb2:
  %v17 = extractvalue { ptr } %v37, 0
  %v18 = extractvalue { ptr, i64 } %v11, 1
  %v19 = icmp ult i64 %v14, %v18
  br i1 %v19, label %bb3, label %bb16
bb3:
  br label %bb4
bb4:
  %v20 = extractvalue { ptr, i64 } %v11, 0
  %v21 = getelementptr inbounds float, ptr %v20, i64 %v14
  %v22 = load float, ptr %v21, align 4
  %v23 = load float, ptr %v17, align 4
  %v24 = call float @_f32_as_oxnum__Real___mul_add(float %v10, float %v22, float %v23) #0
  br label %bb5
bb5:
  store float %v24, ptr %v17, align 4
  br label %bb7
bb6:
  br label %bb7
bb7:
  ret void
bb8:
  %v25 = icmp eq i64 %v14, 18446744073709551615
  br i1 %v25, label %bb12, label %bb9
bb9:
  %v26 = extractvalue { ptr, i64 } %v12, 1
  %v27 = icmp ult i64 %v14, %v26
  %v28 = xor i1 %v27, 1
  br i1 %v28, label %bb11, label %bb10
bb10:
  %v29 = extractvalue { ptr, i64 } %v12, 0
  %v30 = getelementptr inbounds float, ptr %v29, i64 %v14
  %v31 = insertvalue { ptr } undef, ptr %v30, 0
  %v32 = extractvalue { ptr } %v31, 0
  br label %bb13
bb11:
  br label %bb12
bb12:
  %v33 = inttoptr i64 0 to ptr
  %v34 = insertvalue { ptr } undef, ptr %v33, 0
  %v35 = extractvalue { ptr } %v34, 0
  br label %bb13
bb13:
  %v36 = phi ptr [ %v32, %bb10 ], [ %v35, %bb12 ]
  %v37 = insertvalue { ptr } undef, ptr %v36, 0
  %v38 = extractvalue { ptr } %v37, 0
  %v39 = ptrtoint ptr %v38 to i64
  %v40 = sub i64 %v39, 0
  %v41 = icmp ule i64 %v40, 0
  %v42 = add i64 %v40, 0
  %v43 = select i1 %v41, i64 %v42, i64 1
  %v44 = icmp eq i64 %v43, 1
  br i1 %v44, label %bb2, label %bb14
bb14:
  %v45 = icmp eq i64 %v43, 0
  br i1 %v45, label %bb6, label %bb15
bb15:
  unreachable
bb16:
  call void @llvm.trap() #0
  unreachable
}

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckeddECsjJxdVtOJuFJ_4heat(i32 %v0, double %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, i32 %v6, ptr %v7) alwaysinline #0 {
entry:
  %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_ = alloca { ptr, i64, i32 }, align 8
  %v9 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v10 = insertvalue { ptr, i64 } %v9, i64 %v3, 1
  %v11 = insertvalue { ptr, i64, i32 } undef, ptr %v4, 0
  %v12 = insertvalue { ptr, i64, i32 } %v11, i64 %v5, 1
  %v13 = insertvalue { ptr, i64, i32 } %v12, i32 %v6, 2
  br label %bb0
bb0:
  %v14 = phi i32 [ %v0, %entry ]
  %v15 = phi double [ %v1, %entry ]
  %v16 = phi { ptr, i64 } [ %v10, %entry ]
  %v17 = phi { ptr, i64, i32 } [ %v13, %entry ]
  %v18 = phi ptr [ %v7, %entry ]
  store { ptr, i64, i32 } %v17, ptr %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_, align 8
  %v19 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #0
  br label %bb10
bb1:
  %v20 = extractvalue { i64, i64 } %v54, 0
  %v21 = bitcast i64 %v20 to i64
  %v22 = icmp eq i64 %v21, 1
  br i1 %v22, label %bb3, label %bb2
bb2:
  %v23 = icmp eq i64 %v21, 0
  br i1 %v23, label %bb8, label %bb17
bb3:
  %v24 = extractvalue { i64, i64 } %v54, 1
  %v25 = call { ptr } @_RNvMst_NtCs1tM0sXvAtlX_11cuda_device8disjointINtB5_13DisjointSlicedNtNtB7_6thread14Runtime2DIndexE7get_mutCsjJxdVtOJuFJ_4heat(ptr %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_, i64 %v24) #0
  br label %bb4
bb4:
  %v26 = extractvalue { ptr } %v25, 0
  %v27 = ptrtoint ptr %v26 to i64
  %v28 = sub i64 %v27, 0
  %v29 = icmp ule i64 %v28, 0
  %v30 = add i64 %v28, 0
  %v31 = select i1 %v29, i64 %v30, i64 1
  %v32 = icmp eq i64 %v31, 1
  br i1 %v32, label %bb6, label %bb5
bb5:
  %v33 = icmp eq i64 %v31, 0
  br i1 %v33, label %bb7, label %bb17
bb6:
  %v34 = extractvalue { ptr } %v25, 0
  %v35 = zext i32 %v14 to i64
  %v36 = extractvalue { ptr, i64 } %v16, 0
  %v37 = extractvalue { ptr, i64 } %v16, 1
  %v38 = call double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb1_ECsjJxdVtOJuFJ_4heat(i64 %v35, double %v15, ptr %v36, i64 %v37, i64 %v45, i64 %v53) #0
  br label %bb16
bb7:
  br label %bb8
bb8:
  br label %bb9
bb9:
  ret void
bb10:
  %v39 = zext i32 %v19 to i64
  %v40 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #0
  br label %bb11
bb11:
  %v41 = zext i32 %v40 to i64
  %v42 = mul i64 %v39, %v41
  %v43 = call i32 @llvm.nvvm.read.ptx.sreg.tid.y() #0
  br label %bb12
bb12:
  %v44 = zext i32 %v43 to i64
  %v45 = add i64 %v42, %v44
  %v46 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb13
bb13:
  %v47 = zext i32 %v46 to i64
  %v48 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb14
bb14:
  %v49 = zext i32 %v48 to i64
  %v50 = mul i64 %v47, %v49
  %v51 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb15
bb15:
  %v52 = zext i32 %v51 to i64
  %v53 = add i64 %v50, %v52
  %v54 = call { i64, i64 } @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal16index_2d_runtimedNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v18, ptr %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_) #0
  br label %bb1
bb16:
  store double %v38, ptr %v34, align 8
  br label %bb9
bb17:
  unreachable
}

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5dECsjJxdVtOJuFJ_4heat(i32 %v0, double %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, i32 %v6, ptr %v7) alwaysinline #0 {
entry:
  %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_ = alloca { ptr, i64, i32 }, align 8
  %v9 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v10 = insertvalue { ptr, i64 } %v9, i64 %v3, 1
  %v11 = insertvalue { ptr, i64, i32 } undef, ptr %v4, 0
  %v12 = insertvalue { ptr, i64, i32 } %v11, i64 %v5, 1
  %v13 = insertvalue { ptr, i64, i32 } %v12, i32 %v6, 2
  br label %bb0
bb0:
  %v14 = phi i32 [ %v0, %entry ]
  %v15 = phi double [ %v1, %entry ]
  %v16 = phi { ptr, i64 } [ %v10, %entry ]
  %v17 = phi { ptr, i64, i32 } [ %v13, %entry ]
  %v18 = phi ptr [ %v7, %entry ]
  store { ptr, i64, i32 } %v17, ptr %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_, align 8
  %v19 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #0
  br label %bb10
bb1:
  %v20 = extractvalue { i64, i64 } %v54, 0
  %v21 = bitcast i64 %v20 to i64
  %v22 = icmp eq i64 %v21, 1
  br i1 %v22, label %bb3, label %bb2
bb2:
  %v23 = icmp eq i64 %v21, 0
  br i1 %v23, label %bb8, label %bb17
bb3:
  %v24 = extractvalue { i64, i64 } %v54, 1
  %v25 = call { ptr } @_RNvMst_NtCs1tM0sXvAtlX_11cuda_device8disjointINtB5_13DisjointSlicedNtNtB7_6thread14Runtime2DIndexE7get_mutCsjJxdVtOJuFJ_4heat(ptr %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_, i64 %v24) #0
  br label %bb4
bb4:
  %v26 = extractvalue { ptr } %v25, 0
  %v27 = ptrtoint ptr %v26 to i64
  %v28 = sub i64 %v27, 0
  %v29 = icmp ule i64 %v28, 0
  %v30 = add i64 %v28, 0
  %v31 = select i1 %v29, i64 %v30, i64 1
  %v32 = icmp eq i64 %v31, 1
  br i1 %v32, label %bb6, label %bb5
bb5:
  %v33 = icmp eq i64 %v31, 0
  br i1 %v33, label %bb7, label %bb17
bb6:
  %v34 = extractvalue { ptr } %v25, 0
  %v35 = zext i32 %v14 to i64
  %v36 = extractvalue { ptr, i64 } %v16, 0
  %v37 = extractvalue { ptr, i64 } %v16, 1
  %v38 = call double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb0_ECsjJxdVtOJuFJ_4heat(i64 %v35, double %v15, ptr %v36, i64 %v37, i64 %v45, i64 %v53) #0
  br label %bb16
bb7:
  br label %bb8
bb8:
  br label %bb9
bb9:
  ret void
bb10:
  %v39 = zext i32 %v19 to i64
  %v40 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #0
  br label %bb11
bb11:
  %v41 = zext i32 %v40 to i64
  %v42 = mul i64 %v39, %v41
  %v43 = call i32 @llvm.nvvm.read.ptx.sreg.tid.y() #0
  br label %bb12
bb12:
  %v44 = zext i32 %v43 to i64
  %v45 = add i64 %v42, %v44
  %v46 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb13
bb13:
  %v47 = zext i32 %v46 to i64
  %v48 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb14
bb14:
  %v49 = zext i32 %v48 to i64
  %v50 = mul i64 %v47, %v49
  %v51 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb15
bb15:
  %v52 = zext i32 %v51 to i64
  %v53 = add i64 %v50, %v52
  %v54 = call { i64, i64 } @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal16index_2d_runtimedNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v18, ptr %__cuda_oxide_local_x34093234096f7574094469736a6f696e74536c696365_) #0
  br label %bb1
bb16:
  store double %v38, ptr %v34, align 8
  br label %bb9
bb17:
  unreachable
}

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrfECsjJxdVtOJuFJ_4heat(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, ptr %v6, i64 %v7, ptr %v8, i64 %v9, ptr %v10) alwaysinline #0 {
entry:
  %v11 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v12 = insertvalue { ptr, i64 } %v11, i64 %v1, 1
  %v13 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v14 = insertvalue { ptr, i64 } %v13, i64 %v3, 1
  %v15 = insertvalue { ptr, i64 } undef, ptr %v4, 0
  %v16 = insertvalue { ptr, i64 } %v15, i64 %v5, 1
  %v17 = insertvalue { ptr, i64 } undef, ptr %v6, 0
  %v18 = insertvalue { ptr, i64 } %v17, i64 %v7, 1
  %v19 = insertvalue { ptr, i64 } undef, ptr %v8, 0
  %v20 = insertvalue { ptr, i64 } %v19, i64 %v9, 1
  br label %bb0
bb0:
  %v21 = phi { ptr, i64 } [ %v12, %entry ]
  %v22 = phi { ptr, i64 } [ %v14, %entry ]
  %v23 = phi { ptr, i64 } [ %v16, %entry ]
  %v24 = phi { ptr, i64 } [ %v18, %entry ]
  %v25 = phi { ptr, i64 } [ %v20, %entry ]
  %v26 = phi ptr [ %v10, %entry ]
  %v27 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v26) #0
  br label %bb1
bb1:
  %v28 = zext i32 5 to i64
  %v29 = and i64 %v28, 63
  %v30 = lshr i64 %v27, %v29
  %v31 = and i64 %v27, 31
  %v32 = extractvalue { ptr, i64 } %v21, 0
  %v33 = extractvalue { ptr, i64 } %v21, 1
  %v34 = extractvalue { ptr, i64 } %v22, 0
  %v35 = extractvalue { ptr, i64 } %v22, 1
  %v36 = extractvalue { ptr, i64 } %v23, 0
  %v37 = extractvalue { ptr, i64 } %v23, 1
  %v38 = extractvalue { ptr, i64 } %v24, 0
  %v39 = extractvalue { ptr, i64 } %v24, 1
  %v40 = call float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsjJxdVtOJuFJ_4heat(ptr %v32, i64 %v33, ptr %v34, i64 %v35, ptr %v36, i64 %v37, ptr %v38, i64 %v39, i64 %v30, i64 %v31) #0
  br label %bb6
bb2:
  %v41 = extractvalue { ptr, i64 } %v25, 1
  %v42 = icmp ult i64 %v30, %v41
  %v43 = xor i1 %v42, 1
  br i1 %v43, label %bb4, label %bb3
bb3:
  %v44 = extractvalue { ptr, i64 } %v25, 0
  %v45 = getelementptr inbounds float, ptr %v44, i64 %v30
  store float %v46, ptr %v45, align 4
  br label %bb5
bb4:
  br label %bb5
bb5:
  ret void
bb6:
  %v46 = call float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treefEB4_(float %v40) #0
  br label %bb7
bb7:
  %v47 = icmp eq i64 %v31, 0
  br i1 %v47, label %bb2, label %bb5
}

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsjJxdVtOJuFJ_4heat(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4) alwaysinline #0 {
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
  %v12 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v11) #0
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

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpydECsjJxdVtOJuFJ_4heat(double %v0, ptr %v1, i64 %v2, ptr %v3, i64 %v4, ptr %v5) alwaysinline #0 {
entry:
  %v6 = insertvalue { ptr, i64 } undef, ptr %v1, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v2, 1
  %v8 = insertvalue { ptr, i64 } undef, ptr %v3, 0
  %v9 = insertvalue { ptr, i64 } %v8, i64 %v4, 1
  br label %bb0
bb0:
  %v10 = phi double [ %v0, %entry ]
  %v11 = phi { ptr, i64 } [ %v7, %entry ]
  %v12 = phi { ptr, i64 } [ %v9, %entry ]
  %v13 = phi ptr [ %v5, %entry ]
  %v14 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v13) #0
  br label %bb1
bb1:
  %v15 = icmp ne i64 8, 0
  %v16 = xor i1 %v15, 1
  br i1 %v16, label %bb12, label %bb8
bb2:
  %v17 = extractvalue { ptr } %v37, 0
  %v18 = extractvalue { ptr, i64 } %v11, 1
  %v19 = icmp ult i64 %v14, %v18
  br i1 %v19, label %bb3, label %bb16
bb3:
  br label %bb4
bb4:
  %v20 = extractvalue { ptr, i64 } %v11, 0
  %v21 = getelementptr inbounds double, ptr %v20, i64 %v14
  %v22 = load double, ptr %v21, align 8
  %v23 = load double, ptr %v17, align 8
  %v24 = call double @_f64_as_oxnum__Real___mul_add(double %v10, double %v22, double %v23) #0
  br label %bb5
bb5:
  store double %v24, ptr %v17, align 8
  br label %bb7
bb6:
  br label %bb7
bb7:
  ret void
bb8:
  %v25 = icmp eq i64 %v14, 18446744073709551615
  br i1 %v25, label %bb12, label %bb9
bb9:
  %v26 = extractvalue { ptr, i64 } %v12, 1
  %v27 = icmp ult i64 %v14, %v26
  %v28 = xor i1 %v27, 1
  br i1 %v28, label %bb11, label %bb10
bb10:
  %v29 = extractvalue { ptr, i64 } %v12, 0
  %v30 = getelementptr inbounds double, ptr %v29, i64 %v14
  %v31 = insertvalue { ptr } undef, ptr %v30, 0
  %v32 = extractvalue { ptr } %v31, 0
  br label %bb13
bb11:
  br label %bb12
bb12:
  %v33 = inttoptr i64 0 to ptr
  %v34 = insertvalue { ptr } undef, ptr %v33, 0
  %v35 = extractvalue { ptr } %v34, 0
  br label %bb13
bb13:
  %v36 = phi ptr [ %v32, %bb10 ], [ %v35, %bb12 ]
  %v37 = insertvalue { ptr } undef, ptr %v36, 0
  %v38 = extractvalue { ptr } %v37, 0
  %v39 = ptrtoint ptr %v38 to i64
  %v40 = sub i64 %v39, 0
  %v41 = icmp ule i64 %v40, 0
  %v42 = add i64 %v40, 0
  %v43 = select i1 %v41, i64 %v42, i64 1
  %v44 = icmp eq i64 %v43, 1
  br i1 %v44, label %bb2, label %bb14
bb14:
  %v45 = icmp eq i64 %v43, 0
  br i1 %v45, label %bb6, label %bb15
bb15:
  unreachable
bb16:
  call void @llvm.trap() #0
  unreachable
}

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsjJxdVtOJuFJ_4heat(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4) alwaysinline #0 {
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
  %v12 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v11) #0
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

define i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v0) alwaysinline #0 {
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
  %v20 = call i1 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal22one_dimensional_launchNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v1) #0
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

define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsjJxdVtOJuFJ_4heat(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, ptr %v6, i64 %v7, i64 %v8, i64 %v9) #0 {
entry:
  %v10 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v11 = insertvalue { ptr, i64 } %v10, i64 %v1, 1
  %v12 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v13 = insertvalue { ptr, i64 } %v12, i64 %v3, 1
  %v14 = insertvalue { ptr, i64 } undef, ptr %v4, 0
  %v15 = insertvalue { ptr, i64 } %v14, i64 %v5, 1
  %v16 = insertvalue { ptr, i64 } undef, ptr %v6, 0
  %v17 = insertvalue { ptr, i64 } %v16, i64 %v7, 1
  br label %bb0
bb0:
  %v18 = phi { ptr, i64 } [ %v11, %entry ]
  %v19 = phi { ptr, i64 } [ %v13, %entry ]
  %v20 = phi { ptr, i64 } [ %v15, %entry ]
  %v21 = phi { ptr, i64 } [ %v17, %entry ]
  %v22 = phi i64 [ %v8, %entry ]
  %v23 = phi i64 [ %v9, %entry ]
  %v24 = add i64 %v22, 1
  %v25 = extractvalue { ptr, i64 } %v18, 1
  %v26 = icmp ult i64 %v24, %v25
  %v27 = xor i1 %v26, 1
  br i1 %v27, label %bb15, label %bb1
bb1:
  %v28 = extractvalue { ptr, i64 } %v18, 0
  %v29 = getelementptr inbounds i32, ptr %v28, i64 %v24
  %v30 = load i32, ptr %v29, align 4
  %v31 = zext i32 %v30 to i64
  %v32 = icmp ult i64 %v22, %v25
  br i1 %v32, label %bb2, label %bb16
bb2:
  br label %bb3
bb3:
  %v33 = extractvalue { ptr, i64 } %v18, 0
  %v34 = getelementptr inbounds i32, ptr %v33, i64 %v22
  %v35 = load i32, ptr %v34, align 4
  %v36 = zext i32 %v35 to i64
  %v37 = add i64 %v36, %v23
  br label %bb4
bb4:
  %v38 = phi double [ 0.0, %bb3 ], [ %v58, %bb12 ]
  %v39 = phi i64 [ %v37, %bb3 ], [ %v59, %bb12 ]
  %v40 = icmp ult i64 %v39, %v31
  %v41 = xor i1 %v40, 1
  br i1 %v41, label %bb13, label %bb5
bb5:
  %v42 = extractvalue { ptr, i64 } %v20, 1
  %v43 = icmp ult i64 %v39, %v42
  br i1 %v43, label %bb6, label %bb17
bb6:
  br label %bb7
bb7:
  %v44 = extractvalue { ptr, i64 } %v20, 0
  %v45 = getelementptr inbounds double, ptr %v44, i64 %v39
  %v46 = load double, ptr %v45, align 8
  %v47 = extractvalue { ptr, i64 } %v19, 1
  %v48 = icmp ult i64 %v39, %v47
  br i1 %v48, label %bb8, label %bb18
bb8:
  br label %bb9
bb9:
  %v49 = extractvalue { ptr, i64 } %v19, 0
  %v50 = getelementptr inbounds i32, ptr %v49, i64 %v39
  %v51 = load i32, ptr %v50, align 4
  %v52 = zext i32 %v51 to i64
  %v53 = extractvalue { ptr, i64 } %v21, 1
  %v54 = icmp ult i64 %v52, %v53
  br i1 %v54, label %bb10, label %bb19
bb10:
  br label %bb11
bb11:
  %v55 = extractvalue { ptr, i64 } %v21, 0
  %v56 = getelementptr inbounds double, ptr %v55, i64 %v52
  %v57 = load double, ptr %v56, align 8
  %v58 = call double @_f64_as_oxnum__Real___mul_add(double %v46, double %v57, double %v38) #0
  br label %bb12
bb12:
  %v59 = add i64 %v39, 32
  br label %bb4
bb13:
  br label %bb14
bb14:
  br label %bb15
bb15:
  %v60 = phi double [ 0.0, %bb0 ], [ %v38, %bb14 ]
  ret double %v60
bb16:
  call void @llvm.trap() #0
  unreachable
bb17:
  call void @llvm.trap() #0
  unreachable
bb18:
  call void @llvm.trap() #0
  unreachable
bb19:
  call void @llvm.trap() #0
  unreachable
}

define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treedEB4_(double %v0) #0 {
entry:
  br label %bb0
bb0:
  %v1 = phi double [ %v0, %entry ]
  %v2 = call double @_f64_as_oxnum__Real___shfl_xor(double %v1, i32 16) #0
  br label %bb1
bb1:
  %v3 = call double @_f64_as_std__ops__Add___add(double %v1, double %v2) #0
  br label %bb2
bb2:
  %v4 = call double @_f64_as_oxnum__Real___shfl_xor(double %v3, i32 8) #0
  br label %bb3
bb3:
  %v5 = call double @_f64_as_std__ops__Add___add(double %v3, double %v4) #0
  br label %bb4
bb4:
  %v6 = call double @_f64_as_oxnum__Real___shfl_xor(double %v5, i32 4) #0
  br label %bb5
bb5:
  %v7 = call double @_f64_as_std__ops__Add___add(double %v5, double %v6) #0
  br label %bb6
bb6:
  %v8 = call double @_f64_as_oxnum__Real___shfl_xor(double %v7, i32 2) #0
  br label %bb7
bb7:
  %v9 = call double @_f64_as_std__ops__Add___add(double %v7, double %v8) #0
  br label %bb8
bb8:
  %v10 = call double @_f64_as_oxnum__Real___shfl_xor(double %v9, i32 1) #0
  br label %bb9
bb9:
  %v11 = call double @_f64_as_std__ops__Add___add(double %v9, double %v10) #0
  br label %bb10
bb10:
  ret double %v11
}

define { ptr } @_RNvMst_NtCs1tM0sXvAtlX_11cuda_device8disjointINtB5_13DisjointSlicefNtNtB7_6thread14Runtime2DIndexE7get_mutCsjJxdVtOJuFJ_4heat(ptr %v0, i64 %v1) inlinehint #0 {
entry:
  br label %bb0
bb0:
  %v2 = phi ptr [ %v0, %entry ]
  %v3 = phi i64 [ %v1, %entry ]
  %v4 = icmp eq i64 4, 0
  %v5 = xor i1 %v4, 1
  br i1 %v5, label %bb1, label %bb3
bb1:
  %v6 = icmp eq i64 %v3, 18446744073709551615
  br i1 %v6, label %bb3, label %bb2
bb2:
  %v7 = zext i32 32 to i64
  %v8 = and i64 %v7, 63
  %v9 = lshr i64 %v3, %v8
  %v10 = and i64 %v3, 4294967295
  %v11 = load { ptr, i64, i32 }, ptr %v2, align 8
  %v12 = extractvalue { ptr, i64, i32 } %v11, 2
  %v13 = zext i32 %v12 to i64
  %v14 = icmp uge i64 %v10, %v13
  %v15 = xor i1 %v14, 1
  br i1 %v15, label %bb5, label %bb4
bb3:
  %v16 = inttoptr i64 0 to ptr
  %v17 = insertvalue { ptr } undef, ptr %v16, 0
  %v18 = extractvalue { ptr } %v17, 0
  br label %bb9
bb4:
  %v19 = inttoptr i64 0 to ptr
  %v20 = insertvalue { ptr } undef, ptr %v19, 0
  %v21 = extractvalue { ptr } %v20, 0
  br label %bb9
bb5:
  %v22 = mul i64 %v9, %v13
  %v23 = add i64 %v22, %v10
  %v24 = load { ptr, i64, i32 }, ptr %v2, align 8
  %v25 = extractvalue { ptr, i64, i32 } %v24, 1
  %v26 = icmp ult i64 %v23, %v25
  %v27 = xor i1 %v26, 1
  br i1 %v27, label %bb7, label %bb6
bb6:
  %v28 = load { ptr, i64, i32 }, ptr %v2, align 8
  %v29 = extractvalue { ptr, i64, i32 } %v28, 0
  %v30 = getelementptr inbounds float, ptr %v29, i64 %v23
  %v31 = insertvalue { ptr } undef, ptr %v30, 0
  %v32 = extractvalue { ptr } %v31, 0
  br label %bb8
bb7:
  %v33 = inttoptr i64 0 to ptr
  %v34 = insertvalue { ptr } undef, ptr %v33, 0
  %v35 = extractvalue { ptr } %v34, 0
  br label %bb8
bb8:
  %v36 = phi ptr [ %v32, %bb6 ], [ %v35, %bb7 ]
  %v37 = insertvalue { ptr } undef, ptr %v36, 0
  %v38 = extractvalue { ptr } %v37, 0
  br label %bb9
bb9:
  %v39 = phi ptr [ %v18, %bb3 ], [ %v21, %bb4 ], [ %v38, %bb8 ]
  %v40 = insertvalue { ptr } undef, ptr %v39, 0
  ret { ptr } %v40
}

define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb0_ECsjJxdVtOJuFJ_4heat(i64 %v0, float %v1, ptr %v2, i64 %v3, i64 %v4, i64 %v5) #0 {
entry:
  %v6 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v3, 1
  br label %bb0
bb0:
  %v8 = phi i64 [ %v0, %entry ]
  %v9 = phi float [ %v1, %entry ]
  %v10 = phi { ptr, i64 } [ %v7, %entry ]
  %v11 = phi i64 [ %v4, %entry ]
  %v12 = phi i64 [ %v5, %entry ]
  %v13 = mul i64 %v11, %v8
  %v14 = add i64 %v13, %v12
  br label %bb21
bb1:
  %v15 = sub i64 %v14, 1
  br label %bb25
bb2:
  br label %bb3
bb3:
  %v16 = phi float [ 0.0, %bb2 ], [ %v49, %bb24 ]
  %v17 = add i64 %v12, 1
  %v18 = icmp ult i64 %v17, %v8
  %v19 = xor i1 %v18, 1
  br i1 %v19, label %bb5, label %bb4
bb4:
  %v20 = add i64 %v14, 1
  br label %bb29
bb5:
  br label %bb6
bb6:
  %v21 = phi float [ 0.0, %bb5 ], [ %v54, %bb28 ]
  %v22 = icmp ugt i64 %v11, 0
  %v23 = xor i1 %v22, 1
  br i1 %v23, label %bb8, label %bb7
bb7:
  %v24 = sub i64 %v14, %v8
  br label %bb33
bb8:
  br label %bb9
bb9:
  %v25 = phi float [ 0.0, %bb8 ], [ %v59, %bb32 ]
  %v26 = add i64 %v11, 1
  %v27 = icmp ult i64 %v26, %v8
  %v28 = xor i1 %v27, 1
  br i1 %v28, label %bb11, label %bb10
bb10:
  %v29 = add i64 %v14, %v8
  br label %bb37
bb11:
  br label %bb12
bb12:
  %v30 = phi float [ 0.0, %bb11 ], [ %v64, %bb36 ]
  %v31 = call float @_f32_as_oxnum__Real___from_f64(double 4.0) #0
  br label %bb13
bb13:
  %v32 = call float @_f32_as_std__ops__Mul___mul(float %v31, float %v44) #0
  br label %bb14
bb14:
  %v33 = call float @_f32_as_std__ops__Sub___sub(float %v32, float %v16) #0
  br label %bb15
bb15:
  %v34 = call float @_f32_as_std__ops__Sub___sub(float %v33, float %v21) #0
  br label %bb16
bb16:
  %v35 = call float @_f32_as_std__ops__Sub___sub(float %v34, float %v25) #0
  br label %bb17
bb17:
  %v36 = call float @_f32_as_std__ops__Sub___sub(float %v35, float %v30) #0
  br label %bb18
bb18:
  %v37 = call float @_f32_as_std__ops__Mul___mul(float %v9, float %v36) #0
  br label %bb19
bb19:
  ret float %v37
bb20:
  %v38 = icmp ugt i64 %v12, 0
  %v39 = xor i1 %v38, 1
  br i1 %v39, label %bb2, label %bb1
bb21:
  %v40 = extractvalue { ptr, i64 } %v10, 1
  %v41 = icmp ult i64 %v14, %v40
  br i1 %v41, label %bb22, label %bb40
bb22:
  br label %bb23
bb23:
  %v42 = extractvalue { ptr, i64 } %v10, 0
  %v43 = getelementptr inbounds float, ptr %v42, i64 %v14
  %v44 = load float, ptr %v43, align 4
  br label %bb20
bb24:
  br label %bb3
bb25:
  %v45 = extractvalue { ptr, i64 } %v10, 1
  %v46 = icmp ult i64 %v15, %v45
  br i1 %v46, label %bb26, label %bb40
bb26:
  br label %bb27
bb27:
  %v47 = extractvalue { ptr, i64 } %v10, 0
  %v48 = getelementptr inbounds float, ptr %v47, i64 %v15
  %v49 = load float, ptr %v48, align 4
  br label %bb24
bb28:
  br label %bb6
bb29:
  %v50 = extractvalue { ptr, i64 } %v10, 1
  %v51 = icmp ult i64 %v20, %v50
  br i1 %v51, label %bb30, label %bb40
bb30:
  br label %bb31
bb31:
  %v52 = extractvalue { ptr, i64 } %v10, 0
  %v53 = getelementptr inbounds float, ptr %v52, i64 %v20
  %v54 = load float, ptr %v53, align 4
  br label %bb28
bb32:
  br label %bb9
bb33:
  %v55 = extractvalue { ptr, i64 } %v10, 1
  %v56 = icmp ult i64 %v24, %v55
  br i1 %v56, label %bb34, label %bb40
bb34:
  br label %bb35
bb35:
  %v57 = extractvalue { ptr, i64 } %v10, 0
  %v58 = getelementptr inbounds float, ptr %v57, i64 %v24
  %v59 = load float, ptr %v58, align 4
  br label %bb32
bb36:
  br label %bb12
bb37:
  %v60 = extractvalue { ptr, i64 } %v10, 1
  %v61 = icmp ult i64 %v29, %v60
  br i1 %v61, label %bb38, label %bb40
bb38:
  br label %bb39
bb39:
  %v62 = extractvalue { ptr, i64 } %v10, 0
  %v63 = getelementptr inbounds float, ptr %v62, i64 %v29
  %v64 = load float, ptr %v63, align 4
  br label %bb36
bb40:
  call void @llvm.trap() #0
  unreachable
}

declare i32 @llvm.nvvm.read.ptx.sreg.ntid.z()
declare i32 @llvm.nvvm.read.ptx.sreg.nctaid.z()

define { i64, i64 } @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal16index_2d_runtimefNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v0, ptr %v1) alwaysinline #0 {
entry:
  br label %bb0
bb0:
  %v2 = phi ptr [ %v0, %entry ]
  %v3 = phi ptr [ %v1, %entry ]
  %v4 = load { ptr, i64, i32 }, ptr %v3, align 8
  %v5 = extractvalue { ptr, i64, i32 } %v4, 2
  %v6 = zext i32 %v5 to i64
  %v7 = icmp eq i64 %v6, 0
  br i1 %v7, label %bb1, label %bb2
bb1:
  %v8 = insertvalue { i64, i64 } undef, i64 0, 0
  %v9 = extractvalue { i64, i64 } %v8, 0
  %v10 = extractvalue { i64, i64 } %v8, 1
  br label %bb19
bb2:
  %v11 = icmp eq i8 0, 1
  %v12 = xor i1 %v11, 1
  br i1 %v12, label %bb21, label %bb22
bb3:
  %v13 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #0
  br label %bb5
bb4:
  %v14 = insertvalue { i64, i64 } undef, i64 0, 0
  %v15 = extractvalue { i64, i64 } %v14, 0
  %v16 = extractvalue { i64, i64 } %v14, 1
  br label %bb19
bb5:
  %v17 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #0
  br label %bb6
bb6:
  %v18 = call i32 @llvm.nvvm.read.ptx.sreg.tid.y() #0
  br label %bb29
bb7:
  %v19 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb8
bb8:
  %v20 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb35
bb9:
  br label %bb14
bb10:
  %v21 = icmp eq i64 %v83, 18446744073709551615
  br i1 %v21, label %bb11, label %bb12
bb11:
  br label %bb14
bb12:
  %v22 = icmp uge i64 %v83, %v6
  %v23 = xor i1 %v22, 1
  br i1 %v23, label %bb15, label %bb13
bb13:
  br label %bb14
bb14:
  %v24 = insertvalue { i64, i64 } undef, i64 0, 0
  %v25 = extractvalue { i64, i64 } %v24, 0
  %v26 = extractvalue { i64, i64 } %v24, 1
  br label %bb18
bb15:
  %v27 = icmp ugt i64 %v71, 4294967295
  %v28 = xor i1 %v27, 1
  br i1 %v28, label %bb17, label %bb16
bb16:
  %v29 = insertvalue { i64, i64 } undef, i64 0, 0
  %v30 = extractvalue { i64, i64 } %v29, 0
  %v31 = extractvalue { i64, i64 } %v29, 1
  br label %bb18
bb17:
  %v32 = zext i32 32 to i64
  %v33 = and i64 %v32, 63
  %v34 = shl i64 %v71, %v33
  %v35 = or i64 %v34, %v83
  %v36 = icmp eq i64 %v35, 18446744073709551615
  br i1 %v36, label %bb41, label %bb42
bb18:
  %v37 = phi i64 [ %v25, %bb14 ], [ %v30, %bb16 ]
  %v38 = phi i64 [ %v26, %bb14 ], [ %v31, %bb16 ]
  %v39 = insertvalue { i64, i64 } undef, i64 %v37, 0
  %v40 = insertvalue { i64, i64 } %v39, i64 %v38, 1
  %v41 = extractvalue { i64, i64 } %v40, 0
  %v42 = extractvalue { i64, i64 } %v40, 1
  br label %bb19
bb19:
  %v43 = phi i64 [ %v9, %bb1 ], [ %v15, %bb4 ], [ %v41, %bb18 ]
  %v44 = phi i64 [ %v10, %bb1 ], [ %v16, %bb4 ], [ %v42, %bb18 ]
  %v45 = insertvalue { i64, i64 } undef, i64 %v43, 0
  %v46 = insertvalue { i64, i64 } %v45, i64 %v44, 1
  %v47 = extractvalue { i64, i64 } %v46, 0
  %v48 = extractvalue { i64, i64 } %v46, 1
  br label %bb20
bb20:
  %v49 = phi i64 [ %v47, %bb19 ], [ %v88, %bb42 ]
  %v50 = phi i64 [ %v48, %bb19 ], [ %v89, %bb42 ]
  %v51 = insertvalue { i64, i64 } undef, i64 %v49, 0
  %v52 = insertvalue { i64, i64 } %v51, i64 %v50, 1
  ret { i64, i64 } %v52
bb21:
  %v53 = icmp eq i8 0, 2
  %v54 = xor i1 %v53, 1
  br i1 %v54, label %bb23, label %bb22
bb22:
  br label %bb28
bb23:
  %v55 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #0
  br label %bb24
bb24:
  %v56 = icmp eq i32 %v55, 1
  br i1 %v56, label %bb25, label %bb26
bb25:
  %v57 = call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #0
  br label %bb27
bb26:
  br label %bb28
bb27:
  %v58 = icmp eq i32 %v57, 1
  br label %bb28
bb28:
  %v59 = phi i1 [ 1, %bb22 ], [ 0, %bb26 ], [ %v58, %bb27 ]
  %v60 = xor i1 %v59, 1
  br i1 %v60, label %bb4, label %bb3
bb29:
  %v61 = zext i32 %v13 to i64
  %v62 = zext i32 %v17 to i64
  %v63 = zext i32 %v18 to i64
  %v64 = icmp eq i64 %v62, 0
  br i1 %v64, label %bb32, label %bb30
bb30:
  %v65 = sub i64 18446744073709551615, %v63
  %v66 = udiv i64 %v65, %v62
  %v67 = icmp ugt i64 %v61, %v66
  %v68 = xor i1 %v67, 1
  br i1 %v68, label %bb33, label %bb31
bb31:
  br label %bb32
bb32:
  br label %bb34
bb33:
  %v69 = mul i64 %v61, %v62
  %v70 = add i64 %v69, %v63
  br label %bb34
bb34:
  %v71 = phi i64 [ 18446744073709551615, %bb32 ], [ %v70, %bb33 ]
  %v72 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb7
bb35:
  %v73 = zext i32 %v72 to i64
  %v74 = zext i32 %v19 to i64
  %v75 = zext i32 %v20 to i64
  %v76 = icmp eq i64 %v74, 0
  br i1 %v76, label %bb38, label %bb36
bb36:
  %v77 = sub i64 18446744073709551615, %v75
  %v78 = udiv i64 %v77, %v74
  %v79 = icmp ugt i64 %v73, %v78
  %v80 = xor i1 %v79, 1
  br i1 %v80, label %bb39, label %bb37
bb37:
  br label %bb38
bb38:
  br label %bb40
bb39:
  %v81 = mul i64 %v73, %v74
  %v82 = add i64 %v81, %v75
  br label %bb40
bb40:
  %v83 = phi i64 [ 18446744073709551615, %bb38 ], [ %v82, %bb39 ]
  %v84 = icmp eq i64 %v71, 18446744073709551615
  br i1 %v84, label %bb9, label %bb10
bb41:
  br label %bb42
bb42:
  %v85 = phi i64 [ %v35, %bb17 ], [ 18446744073709551615, %bb41 ]
  %v86 = insertvalue { i64, i64 } undef, i64 1, 0
  %v87 = insertvalue { i64, i64 } %v86, i64 %v85, 1
  %v88 = extractvalue { i64, i64 } %v87, 0
  %v89 = extractvalue { i64, i64 } %v87, 1
  br label %bb20
}

define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb1_ECsjJxdVtOJuFJ_4heat(i64 %v0, float %v1, ptr %v2, i64 %v3, i64 %v4, i64 %v5) #0 {
entry:
  %v6 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v3, 1
  br label %bb0
bb0:
  %v8 = phi i64 [ %v0, %entry ]
  %v9 = phi float [ %v1, %entry ]
  %v10 = phi { ptr, i64 } [ %v7, %entry ]
  %v11 = phi i64 [ %v4, %entry ]
  %v12 = phi i64 [ %v5, %entry ]
  %v13 = mul i64 %v11, %v8
  %v14 = add i64 %v13, %v12
  br label %bb21
bb1:
  %v15 = sub i64 %v14, 1
  br label %bb23
bb2:
  br label %bb3
bb3:
  %v16 = phi float [ 0.0, %bb2 ], [ %v49, %bb22 ]
  %v17 = add i64 %v12, 1
  %v18 = icmp ult i64 %v17, %v8
  %v19 = xor i1 %v18, 1
  br i1 %v19, label %bb5, label %bb4
bb4:
  %v20 = add i64 %v14, 1
  br label %bb25
bb5:
  br label %bb6
bb6:
  %v21 = phi float [ 0.0, %bb5 ], [ %v54, %bb24 ]
  %v22 = icmp ugt i64 %v11, 0
  %v23 = xor i1 %v22, 1
  br i1 %v23, label %bb8, label %bb7
bb7:
  %v24 = sub i64 %v14, %v8
  br label %bb27
bb8:
  br label %bb9
bb9:
  %v25 = phi float [ 0.0, %bb8 ], [ %v59, %bb26 ]
  %v26 = add i64 %v11, 1
  %v27 = icmp ult i64 %v26, %v8
  %v28 = xor i1 %v27, 1
  br i1 %v28, label %bb11, label %bb10
bb10:
  %v29 = add i64 %v14, %v8
  br label %bb29
bb11:
  br label %bb12
bb12:
  %v30 = phi float [ 0.0, %bb11 ], [ %v64, %bb28 ]
  %v31 = call float @_f32_as_oxnum__Real___from_f64(double 4.0) #0
  br label %bb13
bb13:
  %v32 = call float @_f32_as_std__ops__Mul___mul(float %v31, float %v44) #0
  br label %bb14
bb14:
  %v33 = call float @_f32_as_std__ops__Sub___sub(float %v32, float %v16) #0
  br label %bb15
bb15:
  %v34 = call float @_f32_as_std__ops__Sub___sub(float %v33, float %v21) #0
  br label %bb16
bb16:
  %v35 = call float @_f32_as_std__ops__Sub___sub(float %v34, float %v25) #0
  br label %bb17
bb17:
  %v36 = call float @_f32_as_std__ops__Sub___sub(float %v35, float %v30) #0
  br label %bb18
bb18:
  %v37 = call float @_f32_as_std__ops__Mul___mul(float %v9, float %v36) #0
  br label %bb19
bb19:
  ret float %v37
bb20:
  %v38 = icmp ugt i64 %v12, 0
  %v39 = xor i1 %v38, 1
  br i1 %v39, label %bb2, label %bb1
bb21:
  %v40 = extractvalue { ptr, i64 } %v10, 1
  %v41 = icmp ult i64 %v14, %v40
  %v42 = extractvalue { ptr, i64 } %v10, 0
  %v43 = getelementptr inbounds float, ptr %v42, i64 %v14
  %v44 = load float, ptr %v43, align 4
  br label %bb20
bb22:
  br label %bb3
bb23:
  %v45 = extractvalue { ptr, i64 } %v10, 1
  %v46 = icmp ult i64 %v15, %v45
  %v47 = extractvalue { ptr, i64 } %v10, 0
  %v48 = getelementptr inbounds float, ptr %v47, i64 %v15
  %v49 = load float, ptr %v48, align 4
  br label %bb22
bb24:
  br label %bb6
bb25:
  %v50 = extractvalue { ptr, i64 } %v10, 1
  %v51 = icmp ult i64 %v20, %v50
  %v52 = extractvalue { ptr, i64 } %v10, 0
  %v53 = getelementptr inbounds float, ptr %v52, i64 %v20
  %v54 = load float, ptr %v53, align 4
  br label %bb24
bb26:
  br label %bb9
bb27:
  %v55 = extractvalue { ptr, i64 } %v10, 1
  %v56 = icmp ult i64 %v24, %v55
  %v57 = extractvalue { ptr, i64 } %v10, 0
  %v58 = getelementptr inbounds float, ptr %v57, i64 %v24
  %v59 = load float, ptr %v58, align 4
  br label %bb26
bb28:
  br label %bb12
bb29:
  %v60 = extractvalue { ptr, i64 } %v10, 1
  %v61 = icmp ult i64 %v29, %v60
  %v62 = extractvalue { ptr, i64 } %v10, 0
  %v63 = getelementptr inbounds float, ptr %v62, i64 %v29
  %v64 = load float, ptr %v63, align 4
  br label %bb28
}

declare float @__nv_fmaf(float, float, float)

define float @_f32_as_oxnum__Real___mul_add(float %v0, float %v1, float %v2) alwaysinline #0 {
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

define { ptr } @_RNvMst_NtCs1tM0sXvAtlX_11cuda_device8disjointINtB5_13DisjointSlicedNtNtB7_6thread14Runtime2DIndexE7get_mutCsjJxdVtOJuFJ_4heat(ptr %v0, i64 %v1) inlinehint #0 {
entry:
  br label %bb0
bb0:
  %v2 = phi ptr [ %v0, %entry ]
  %v3 = phi i64 [ %v1, %entry ]
  %v4 = icmp eq i64 8, 0
  %v5 = xor i1 %v4, 1
  br i1 %v5, label %bb1, label %bb3
bb1:
  %v6 = icmp eq i64 %v3, 18446744073709551615
  br i1 %v6, label %bb3, label %bb2
bb2:
  %v7 = zext i32 32 to i64
  %v8 = and i64 %v7, 63
  %v9 = lshr i64 %v3, %v8
  %v10 = and i64 %v3, 4294967295
  %v11 = load { ptr, i64, i32 }, ptr %v2, align 8
  %v12 = extractvalue { ptr, i64, i32 } %v11, 2
  %v13 = zext i32 %v12 to i64
  %v14 = icmp uge i64 %v10, %v13
  %v15 = xor i1 %v14, 1
  br i1 %v15, label %bb5, label %bb4
bb3:
  %v16 = inttoptr i64 0 to ptr
  %v17 = insertvalue { ptr } undef, ptr %v16, 0
  %v18 = extractvalue { ptr } %v17, 0
  br label %bb9
bb4:
  %v19 = inttoptr i64 0 to ptr
  %v20 = insertvalue { ptr } undef, ptr %v19, 0
  %v21 = extractvalue { ptr } %v20, 0
  br label %bb9
bb5:
  %v22 = mul i64 %v9, %v13
  %v23 = add i64 %v22, %v10
  %v24 = load { ptr, i64, i32 }, ptr %v2, align 8
  %v25 = extractvalue { ptr, i64, i32 } %v24, 1
  %v26 = icmp ult i64 %v23, %v25
  %v27 = xor i1 %v26, 1
  br i1 %v27, label %bb7, label %bb6
bb6:
  %v28 = load { ptr, i64, i32 }, ptr %v2, align 8
  %v29 = extractvalue { ptr, i64, i32 } %v28, 0
  %v30 = getelementptr inbounds double, ptr %v29, i64 %v23
  %v31 = insertvalue { ptr } undef, ptr %v30, 0
  %v32 = extractvalue { ptr } %v31, 0
  br label %bb8
bb7:
  %v33 = inttoptr i64 0 to ptr
  %v34 = insertvalue { ptr } undef, ptr %v33, 0
  %v35 = extractvalue { ptr } %v34, 0
  br label %bb8
bb8:
  %v36 = phi ptr [ %v32, %bb6 ], [ %v35, %bb7 ]
  %v37 = insertvalue { ptr } undef, ptr %v36, 0
  %v38 = extractvalue { ptr } %v37, 0
  br label %bb9
bb9:
  %v39 = phi ptr [ %v18, %bb3 ], [ %v21, %bb4 ], [ %v38, %bb8 ]
  %v40 = insertvalue { ptr } undef, ptr %v39, 0
  ret { ptr } %v40
}

define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb1_ECsjJxdVtOJuFJ_4heat(i64 %v0, double %v1, ptr %v2, i64 %v3, i64 %v4, i64 %v5) #0 {
entry:
  %v6 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v3, 1
  br label %bb0
bb0:
  %v8 = phi i64 [ %v0, %entry ]
  %v9 = phi double [ %v1, %entry ]
  %v10 = phi { ptr, i64 } [ %v7, %entry ]
  %v11 = phi i64 [ %v4, %entry ]
  %v12 = phi i64 [ %v5, %entry ]
  %v13 = mul i64 %v11, %v8
  %v14 = add i64 %v13, %v12
  br label %bb21
bb1:
  %v15 = sub i64 %v14, 1
  br label %bb23
bb2:
  br label %bb3
bb3:
  %v16 = phi double [ 0.0, %bb2 ], [ %v49, %bb22 ]
  %v17 = add i64 %v12, 1
  %v18 = icmp ult i64 %v17, %v8
  %v19 = xor i1 %v18, 1
  br i1 %v19, label %bb5, label %bb4
bb4:
  %v20 = add i64 %v14, 1
  br label %bb25
bb5:
  br label %bb6
bb6:
  %v21 = phi double [ 0.0, %bb5 ], [ %v54, %bb24 ]
  %v22 = icmp ugt i64 %v11, 0
  %v23 = xor i1 %v22, 1
  br i1 %v23, label %bb8, label %bb7
bb7:
  %v24 = sub i64 %v14, %v8
  br label %bb27
bb8:
  br label %bb9
bb9:
  %v25 = phi double [ 0.0, %bb8 ], [ %v59, %bb26 ]
  %v26 = add i64 %v11, 1
  %v27 = icmp ult i64 %v26, %v8
  %v28 = xor i1 %v27, 1
  br i1 %v28, label %bb11, label %bb10
bb10:
  %v29 = add i64 %v14, %v8
  br label %bb29
bb11:
  br label %bb12
bb12:
  %v30 = phi double [ 0.0, %bb11 ], [ %v64, %bb28 ]
  %v31 = call double @_f64_as_oxnum__Real___from_f64(double 4.0) #0
  br label %bb13
bb13:
  %v32 = call double @_f64_as_std__ops__Mul___mul(double %v31, double %v44) #0
  br label %bb14
bb14:
  %v33 = call double @_f64_as_std__ops__Sub___sub(double %v32, double %v16) #0
  br label %bb15
bb15:
  %v34 = call double @_f64_as_std__ops__Sub___sub(double %v33, double %v21) #0
  br label %bb16
bb16:
  %v35 = call double @_f64_as_std__ops__Sub___sub(double %v34, double %v25) #0
  br label %bb17
bb17:
  %v36 = call double @_f64_as_std__ops__Sub___sub(double %v35, double %v30) #0
  br label %bb18
bb18:
  %v37 = call double @_f64_as_std__ops__Mul___mul(double %v9, double %v36) #0
  br label %bb19
bb19:
  ret double %v37
bb20:
  %v38 = icmp ugt i64 %v12, 0
  %v39 = xor i1 %v38, 1
  br i1 %v39, label %bb2, label %bb1
bb21:
  %v40 = extractvalue { ptr, i64 } %v10, 1
  %v41 = icmp ult i64 %v14, %v40
  %v42 = extractvalue { ptr, i64 } %v10, 0
  %v43 = getelementptr inbounds double, ptr %v42, i64 %v14
  %v44 = load double, ptr %v43, align 8
  br label %bb20
bb22:
  br label %bb3
bb23:
  %v45 = extractvalue { ptr, i64 } %v10, 1
  %v46 = icmp ult i64 %v15, %v45
  %v47 = extractvalue { ptr, i64 } %v10, 0
  %v48 = getelementptr inbounds double, ptr %v47, i64 %v15
  %v49 = load double, ptr %v48, align 8
  br label %bb22
bb24:
  br label %bb6
bb25:
  %v50 = extractvalue { ptr, i64 } %v10, 1
  %v51 = icmp ult i64 %v20, %v50
  %v52 = extractvalue { ptr, i64 } %v10, 0
  %v53 = getelementptr inbounds double, ptr %v52, i64 %v20
  %v54 = load double, ptr %v53, align 8
  br label %bb24
bb26:
  br label %bb9
bb27:
  %v55 = extractvalue { ptr, i64 } %v10, 1
  %v56 = icmp ult i64 %v24, %v55
  %v57 = extractvalue { ptr, i64 } %v10, 0
  %v58 = getelementptr inbounds double, ptr %v57, i64 %v24
  %v59 = load double, ptr %v58, align 8
  br label %bb26
bb28:
  br label %bb12
bb29:
  %v60 = extractvalue { ptr, i64 } %v10, 1
  %v61 = icmp ult i64 %v29, %v60
  %v62 = extractvalue { ptr, i64 } %v10, 0
  %v63 = getelementptr inbounds double, ptr %v62, i64 %v29
  %v64 = load double, ptr %v63, align 8
  br label %bb28
}

define { i64, i64 } @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal16index_2d_runtimedNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v0, ptr %v1) alwaysinline #0 {
entry:
  br label %bb0
bb0:
  %v2 = phi ptr [ %v0, %entry ]
  %v3 = phi ptr [ %v1, %entry ]
  %v4 = load { ptr, i64, i32 }, ptr %v3, align 8
  %v5 = extractvalue { ptr, i64, i32 } %v4, 2
  %v6 = zext i32 %v5 to i64
  %v7 = icmp eq i64 %v6, 0
  br i1 %v7, label %bb1, label %bb2
bb1:
  %v8 = insertvalue { i64, i64 } undef, i64 0, 0
  %v9 = extractvalue { i64, i64 } %v8, 0
  %v10 = extractvalue { i64, i64 } %v8, 1
  br label %bb19
bb2:
  %v11 = icmp eq i8 0, 1
  %v12 = xor i1 %v11, 1
  br i1 %v12, label %bb21, label %bb22
bb3:
  %v13 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #0
  br label %bb5
bb4:
  %v14 = insertvalue { i64, i64 } undef, i64 0, 0
  %v15 = extractvalue { i64, i64 } %v14, 0
  %v16 = extractvalue { i64, i64 } %v14, 1
  br label %bb19
bb5:
  %v17 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #0
  br label %bb6
bb6:
  %v18 = call i32 @llvm.nvvm.read.ptx.sreg.tid.y() #0
  br label %bb29
bb7:
  %v19 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #0
  br label %bb8
bb8:
  %v20 = call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #0
  br label %bb35
bb9:
  br label %bb14
bb10:
  %v21 = icmp eq i64 %v83, 18446744073709551615
  br i1 %v21, label %bb11, label %bb12
bb11:
  br label %bb14
bb12:
  %v22 = icmp uge i64 %v83, %v6
  %v23 = xor i1 %v22, 1
  br i1 %v23, label %bb15, label %bb13
bb13:
  br label %bb14
bb14:
  %v24 = insertvalue { i64, i64 } undef, i64 0, 0
  %v25 = extractvalue { i64, i64 } %v24, 0
  %v26 = extractvalue { i64, i64 } %v24, 1
  br label %bb18
bb15:
  %v27 = icmp ugt i64 %v71, 4294967295
  %v28 = xor i1 %v27, 1
  br i1 %v28, label %bb17, label %bb16
bb16:
  %v29 = insertvalue { i64, i64 } undef, i64 0, 0
  %v30 = extractvalue { i64, i64 } %v29, 0
  %v31 = extractvalue { i64, i64 } %v29, 1
  br label %bb18
bb17:
  %v32 = zext i32 32 to i64
  %v33 = and i64 %v32, 63
  %v34 = shl i64 %v71, %v33
  %v35 = or i64 %v34, %v83
  %v36 = icmp eq i64 %v35, 18446744073709551615
  br i1 %v36, label %bb41, label %bb42
bb18:
  %v37 = phi i64 [ %v25, %bb14 ], [ %v30, %bb16 ]
  %v38 = phi i64 [ %v26, %bb14 ], [ %v31, %bb16 ]
  %v39 = insertvalue { i64, i64 } undef, i64 %v37, 0
  %v40 = insertvalue { i64, i64 } %v39, i64 %v38, 1
  %v41 = extractvalue { i64, i64 } %v40, 0
  %v42 = extractvalue { i64, i64 } %v40, 1
  br label %bb19
bb19:
  %v43 = phi i64 [ %v9, %bb1 ], [ %v15, %bb4 ], [ %v41, %bb18 ]
  %v44 = phi i64 [ %v10, %bb1 ], [ %v16, %bb4 ], [ %v42, %bb18 ]
  %v45 = insertvalue { i64, i64 } undef, i64 %v43, 0
  %v46 = insertvalue { i64, i64 } %v45, i64 %v44, 1
  %v47 = extractvalue { i64, i64 } %v46, 0
  %v48 = extractvalue { i64, i64 } %v46, 1
  br label %bb20
bb20:
  %v49 = phi i64 [ %v47, %bb19 ], [ %v88, %bb42 ]
  %v50 = phi i64 [ %v48, %bb19 ], [ %v89, %bb42 ]
  %v51 = insertvalue { i64, i64 } undef, i64 %v49, 0
  %v52 = insertvalue { i64, i64 } %v51, i64 %v50, 1
  ret { i64, i64 } %v52
bb21:
  %v53 = icmp eq i8 0, 2
  %v54 = xor i1 %v53, 1
  br i1 %v54, label %bb23, label %bb22
bb22:
  br label %bb28
bb23:
  %v55 = call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #0
  br label %bb24
bb24:
  %v56 = icmp eq i32 %v55, 1
  br i1 %v56, label %bb25, label %bb26
bb25:
  %v57 = call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #0
  br label %bb27
bb26:
  br label %bb28
bb27:
  %v58 = icmp eq i32 %v57, 1
  br label %bb28
bb28:
  %v59 = phi i1 [ 1, %bb22 ], [ 0, %bb26 ], [ %v58, %bb27 ]
  %v60 = xor i1 %v59, 1
  br i1 %v60, label %bb4, label %bb3
bb29:
  %v61 = zext i32 %v13 to i64
  %v62 = zext i32 %v17 to i64
  %v63 = zext i32 %v18 to i64
  %v64 = icmp eq i64 %v62, 0
  br i1 %v64, label %bb32, label %bb30
bb30:
  %v65 = sub i64 18446744073709551615, %v63
  %v66 = udiv i64 %v65, %v62
  %v67 = icmp ugt i64 %v61, %v66
  %v68 = xor i1 %v67, 1
  br i1 %v68, label %bb33, label %bb31
bb31:
  br label %bb32
bb32:
  br label %bb34
bb33:
  %v69 = mul i64 %v61, %v62
  %v70 = add i64 %v69, %v63
  br label %bb34
bb34:
  %v71 = phi i64 [ 18446744073709551615, %bb32 ], [ %v70, %bb33 ]
  %v72 = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #0
  br label %bb7
bb35:
  %v73 = zext i32 %v72 to i64
  %v74 = zext i32 %v19 to i64
  %v75 = zext i32 %v20 to i64
  %v76 = icmp eq i64 %v74, 0
  br i1 %v76, label %bb38, label %bb36
bb36:
  %v77 = sub i64 18446744073709551615, %v75
  %v78 = udiv i64 %v77, %v74
  %v79 = icmp ugt i64 %v73, %v78
  %v80 = xor i1 %v79, 1
  br i1 %v80, label %bb39, label %bb37
bb37:
  br label %bb38
bb38:
  br label %bb40
bb39:
  %v81 = mul i64 %v73, %v74
  %v82 = add i64 %v81, %v75
  br label %bb40
bb40:
  %v83 = phi i64 [ 18446744073709551615, %bb38 ], [ %v82, %bb39 ]
  %v84 = icmp eq i64 %v71, 18446744073709551615
  br i1 %v84, label %bb9, label %bb10
bb41:
  br label %bb42
bb42:
  %v85 = phi i64 [ %v35, %bb17 ], [ 18446744073709551615, %bb41 ]
  %v86 = insertvalue { i64, i64 } undef, i64 1, 0
  %v87 = insertvalue { i64, i64 } %v86, i64 %v85, 1
  %v88 = extractvalue { i64, i64 } %v87, 0
  %v89 = extractvalue { i64, i64 } %v87, 1
  br label %bb20
}

define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb0_ECsjJxdVtOJuFJ_4heat(i64 %v0, double %v1, ptr %v2, i64 %v3, i64 %v4, i64 %v5) #0 {
entry:
  %v6 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v7 = insertvalue { ptr, i64 } %v6, i64 %v3, 1
  br label %bb0
bb0:
  %v8 = phi i64 [ %v0, %entry ]
  %v9 = phi double [ %v1, %entry ]
  %v10 = phi { ptr, i64 } [ %v7, %entry ]
  %v11 = phi i64 [ %v4, %entry ]
  %v12 = phi i64 [ %v5, %entry ]
  %v13 = mul i64 %v11, %v8
  %v14 = add i64 %v13, %v12
  br label %bb21
bb1:
  %v15 = sub i64 %v14, 1
  br label %bb25
bb2:
  br label %bb3
bb3:
  %v16 = phi double [ 0.0, %bb2 ], [ %v49, %bb24 ]
  %v17 = add i64 %v12, 1
  %v18 = icmp ult i64 %v17, %v8
  %v19 = xor i1 %v18, 1
  br i1 %v19, label %bb5, label %bb4
bb4:
  %v20 = add i64 %v14, 1
  br label %bb29
bb5:
  br label %bb6
bb6:
  %v21 = phi double [ 0.0, %bb5 ], [ %v54, %bb28 ]
  %v22 = icmp ugt i64 %v11, 0
  %v23 = xor i1 %v22, 1
  br i1 %v23, label %bb8, label %bb7
bb7:
  %v24 = sub i64 %v14, %v8
  br label %bb33
bb8:
  br label %bb9
bb9:
  %v25 = phi double [ 0.0, %bb8 ], [ %v59, %bb32 ]
  %v26 = add i64 %v11, 1
  %v27 = icmp ult i64 %v26, %v8
  %v28 = xor i1 %v27, 1
  br i1 %v28, label %bb11, label %bb10
bb10:
  %v29 = add i64 %v14, %v8
  br label %bb37
bb11:
  br label %bb12
bb12:
  %v30 = phi double [ 0.0, %bb11 ], [ %v64, %bb36 ]
  %v31 = call double @_f64_as_oxnum__Real___from_f64(double 4.0) #0
  br label %bb13
bb13:
  %v32 = call double @_f64_as_std__ops__Mul___mul(double %v31, double %v44) #0
  br label %bb14
bb14:
  %v33 = call double @_f64_as_std__ops__Sub___sub(double %v32, double %v16) #0
  br label %bb15
bb15:
  %v34 = call double @_f64_as_std__ops__Sub___sub(double %v33, double %v21) #0
  br label %bb16
bb16:
  %v35 = call double @_f64_as_std__ops__Sub___sub(double %v34, double %v25) #0
  br label %bb17
bb17:
  %v36 = call double @_f64_as_std__ops__Sub___sub(double %v35, double %v30) #0
  br label %bb18
bb18:
  %v37 = call double @_f64_as_std__ops__Mul___mul(double %v9, double %v36) #0
  br label %bb19
bb19:
  ret double %v37
bb20:
  %v38 = icmp ugt i64 %v12, 0
  %v39 = xor i1 %v38, 1
  br i1 %v39, label %bb2, label %bb1
bb21:
  %v40 = extractvalue { ptr, i64 } %v10, 1
  %v41 = icmp ult i64 %v14, %v40
  br i1 %v41, label %bb22, label %bb40
bb22:
  br label %bb23
bb23:
  %v42 = extractvalue { ptr, i64 } %v10, 0
  %v43 = getelementptr inbounds double, ptr %v42, i64 %v14
  %v44 = load double, ptr %v43, align 8
  br label %bb20
bb24:
  br label %bb3
bb25:
  %v45 = extractvalue { ptr, i64 } %v10, 1
  %v46 = icmp ult i64 %v15, %v45
  br i1 %v46, label %bb26, label %bb40
bb26:
  br label %bb27
bb27:
  %v47 = extractvalue { ptr, i64 } %v10, 0
  %v48 = getelementptr inbounds double, ptr %v47, i64 %v15
  %v49 = load double, ptr %v48, align 8
  br label %bb24
bb28:
  br label %bb6
bb29:
  %v50 = extractvalue { ptr, i64 } %v10, 1
  %v51 = icmp ult i64 %v20, %v50
  br i1 %v51, label %bb30, label %bb40
bb30:
  br label %bb31
bb31:
  %v52 = extractvalue { ptr, i64 } %v10, 0
  %v53 = getelementptr inbounds double, ptr %v52, i64 %v20
  %v54 = load double, ptr %v53, align 8
  br label %bb28
bb32:
  br label %bb9
bb33:
  %v55 = extractvalue { ptr, i64 } %v10, 1
  %v56 = icmp ult i64 %v24, %v55
  br i1 %v56, label %bb34, label %bb40
bb34:
  br label %bb35
bb35:
  %v57 = extractvalue { ptr, i64 } %v10, 0
  %v58 = getelementptr inbounds double, ptr %v57, i64 %v24
  %v59 = load double, ptr %v58, align 8
  br label %bb32
bb36:
  br label %bb12
bb37:
  %v60 = extractvalue { ptr, i64 } %v10, 1
  %v61 = icmp ult i64 %v29, %v60
  br i1 %v61, label %bb38, label %bb40
bb38:
  br label %bb39
bb39:
  %v62 = extractvalue { ptr, i64 } %v10, 0
  %v63 = getelementptr inbounds double, ptr %v62, i64 %v29
  %v64 = load double, ptr %v63, align 8
  br label %bb36
bb40:
  call void @llvm.trap() #0
  unreachable
}

define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsjJxdVtOJuFJ_4heat(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, ptr %v6, i64 %v7, i64 %v8, i64 %v9) #0 {
entry:
  %v10 = insertvalue { ptr, i64 } undef, ptr %v0, 0
  %v11 = insertvalue { ptr, i64 } %v10, i64 %v1, 1
  %v12 = insertvalue { ptr, i64 } undef, ptr %v2, 0
  %v13 = insertvalue { ptr, i64 } %v12, i64 %v3, 1
  %v14 = insertvalue { ptr, i64 } undef, ptr %v4, 0
  %v15 = insertvalue { ptr, i64 } %v14, i64 %v5, 1
  %v16 = insertvalue { ptr, i64 } undef, ptr %v6, 0
  %v17 = insertvalue { ptr, i64 } %v16, i64 %v7, 1
  br label %bb0
bb0:
  %v18 = phi { ptr, i64 } [ %v11, %entry ]
  %v19 = phi { ptr, i64 } [ %v13, %entry ]
  %v20 = phi { ptr, i64 } [ %v15, %entry ]
  %v21 = phi { ptr, i64 } [ %v17, %entry ]
  %v22 = phi i64 [ %v8, %entry ]
  %v23 = phi i64 [ %v9, %entry ]
  %v24 = add i64 %v22, 1
  %v25 = extractvalue { ptr, i64 } %v18, 1
  %v26 = icmp ult i64 %v24, %v25
  %v27 = xor i1 %v26, 1
  br i1 %v27, label %bb15, label %bb1
bb1:
  %v28 = extractvalue { ptr, i64 } %v18, 0
  %v29 = getelementptr inbounds i32, ptr %v28, i64 %v24
  %v30 = load i32, ptr %v29, align 4
  %v31 = zext i32 %v30 to i64
  %v32 = icmp ult i64 %v22, %v25
  br i1 %v32, label %bb2, label %bb16
bb2:
  br label %bb3
bb3:
  %v33 = extractvalue { ptr, i64 } %v18, 0
  %v34 = getelementptr inbounds i32, ptr %v33, i64 %v22
  %v35 = load i32, ptr %v34, align 4
  %v36 = zext i32 %v35 to i64
  %v37 = add i64 %v36, %v23
  br label %bb4
bb4:
  %v38 = phi float [ 0.0, %bb3 ], [ %v58, %bb12 ]
  %v39 = phi i64 [ %v37, %bb3 ], [ %v59, %bb12 ]
  %v40 = icmp ult i64 %v39, %v31
  %v41 = xor i1 %v40, 1
  br i1 %v41, label %bb13, label %bb5
bb5:
  %v42 = extractvalue { ptr, i64 } %v20, 1
  %v43 = icmp ult i64 %v39, %v42
  br i1 %v43, label %bb6, label %bb17
bb6:
  br label %bb7
bb7:
  %v44 = extractvalue { ptr, i64 } %v20, 0
  %v45 = getelementptr inbounds float, ptr %v44, i64 %v39
  %v46 = load float, ptr %v45, align 4
  %v47 = extractvalue { ptr, i64 } %v19, 1
  %v48 = icmp ult i64 %v39, %v47
  br i1 %v48, label %bb8, label %bb18
bb8:
  br label %bb9
bb9:
  %v49 = extractvalue { ptr, i64 } %v19, 0
  %v50 = getelementptr inbounds i32, ptr %v49, i64 %v39
  %v51 = load i32, ptr %v50, align 4
  %v52 = zext i32 %v51 to i64
  %v53 = extractvalue { ptr, i64 } %v21, 1
  %v54 = icmp ult i64 %v52, %v53
  br i1 %v54, label %bb10, label %bb19
bb10:
  br label %bb11
bb11:
  %v55 = extractvalue { ptr, i64 } %v21, 0
  %v56 = getelementptr inbounds float, ptr %v55, i64 %v52
  %v57 = load float, ptr %v56, align 4
  %v58 = call float @_f32_as_oxnum__Real___mul_add(float %v46, float %v57, float %v38) #0
  br label %bb12
bb12:
  %v59 = add i64 %v39, 32
  br label %bb4
bb13:
  br label %bb14
bb14:
  br label %bb15
bb15:
  %v60 = phi float [ 0.0, %bb0 ], [ %v38, %bb14 ]
  ret float %v60
bb16:
  call void @llvm.trap() #0
  unreachable
bb17:
  call void @llvm.trap() #0
  unreachable
bb18:
  call void @llvm.trap() #0
  unreachable
bb19:
  call void @llvm.trap() #0
  unreachable
}

define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treefEB4_(float %v0) #0 {
entry:
  br label %bb0
bb0:
  %v1 = phi float [ %v0, %entry ]
  %v2 = call float @_f32_as_oxnum__Real___shfl_xor(float %v1, i32 16) #0
  br label %bb1
bb1:
  %v3 = call float @_f32_as_std__ops__Add___add(float %v1, float %v2) #0
  br label %bb2
bb2:
  %v4 = call float @_f32_as_oxnum__Real___shfl_xor(float %v3, i32 8) #0
  br label %bb3
bb3:
  %v5 = call float @_f32_as_std__ops__Add___add(float %v3, float %v4) #0
  br label %bb4
bb4:
  %v6 = call float @_f32_as_oxnum__Real___shfl_xor(float %v5, i32 4) #0
  br label %bb5
bb5:
  %v7 = call float @_f32_as_std__ops__Add___add(float %v5, float %v6) #0
  br label %bb6
bb6:
  %v8 = call float @_f32_as_oxnum__Real___shfl_xor(float %v7, i32 2) #0
  br label %bb7
bb7:
  %v9 = call float @_f32_as_std__ops__Add___add(float %v7, float %v8) #0
  br label %bb8
bb8:
  %v10 = call float @_f32_as_oxnum__Real___shfl_xor(float %v9, i32 1) #0
  br label %bb9
bb9:
  %v11 = call float @_f32_as_std__ops__Add___add(float %v9, float %v10) #0
  br label %bb10
bb10:
  ret float %v11
}

declare double @__nv_fma(double, double, double)

define double @_f64_as_oxnum__Real___mul_add(double %v0, double %v1, double %v2) alwaysinline #0 {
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

declare i32 @llvm.nvvm.read.ptx.sreg.nctaid.y()

define i1 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal22one_dimensional_launchNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjJxdVtOJuFJ_4heat(ptr %v0) alwaysinline #0 {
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

define double @_f64_as_oxnum__Real___shfl_xor(double %v0, i32 %v1) alwaysinline #0 {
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

define float @_f32_as_oxnum__Real___from_f64(double %v0) alwaysinline #0 {
entry:
  br label %bb0
bb0:
  %v1 = phi double [ %v0, %entry ]
  %v2 = fptrunc double %v1 to float
  ret float %v2
}

define float @_f32_as_std__ops__Mul___mul(float %v0, float %v1) inlinehint #0 {
entry:
  br label %bb0
bb0:
  %v2 = phi float [ %v0, %entry ]
  %v3 = phi float [ %v1, %entry ]
  %v4 = fmul contract float %v2, %v3
  ret float %v4
}

define float @_f32_as_std__ops__Sub___sub(float %v0, float %v1) inlinehint #0 {
entry:
  br label %bb0
bb0:
  %v2 = phi float [ %v0, %entry ]
  %v3 = phi float [ %v1, %entry ]
  %v4 = fsub contract float %v2, %v3
  ret float %v4
}

define double @_f64_as_oxnum__Real___from_f64(double %v0) alwaysinline #0 {
entry:
  br label %bb0
bb0:
  %v1 = phi double [ %v0, %entry ]
  ret double %v1
}

define double @_f64_as_std__ops__Mul___mul(double %v0, double %v1) inlinehint #0 {
entry:
  br label %bb0
bb0:
  %v2 = phi double [ %v0, %entry ]
  %v3 = phi double [ %v1, %entry ]
  %v4 = fmul contract double %v2, %v3
  ret double %v4
}

define double @_f64_as_std__ops__Sub___sub(double %v0, double %v1) inlinehint #0 {
entry:
  br label %bb0
bb0:
  %v2 = phi double [ %v0, %entry ]
  %v3 = phi double [ %v1, %entry ]
  %v4 = fsub contract double %v2, %v3
  ret double %v4
}

declare float @llvm.nvvm.shfl.sync.bfly.f32(i32, float, i32, i32) #0

define float @_f32_as_oxnum__Real___shfl_xor(float %v0, i32 %v1) alwaysinline #0 {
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


@llvm.used = appending global [18 x ptr] [ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsjJxdVtOJuFJ_4heat, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsjJxdVtOJuFJ_4heat, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb0_ECsjJxdVtOJuFJ_4heat, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb1_ECsjJxdVtOJuFJ_4heat, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb0_ECsjJxdVtOJuFJ_4heat, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb1_ECsjJxdVtOJuFJ_4heat, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treedEB4_, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treefEB4_, ptr @axpy_TID_3fc06621bd6818d242ab6ebb348aa2e3, ptr @axpy_TID_f4f35e72a208196f784432629df34d58, ptr @copy_TID_6bc8b1ae90f394206fd5d246d8f6f54f, ptr @copy_TID_f400e0671c254a85fea60f8f618b7ca9, ptr @laplace5_TID_12f0c378c8981ecb4ca1d419eaee3861, ptr @laplace5_TID_8b4bc57cb81f2c45b4d2dd28736e2ff2, ptr @laplace5_unchecked_TID_3bc56ccfd68b89df9ecaae4e1da24627, ptr @laplace5_unchecked_TID_b6a58728f4dc245f5f2f9bb9bc75b5b4, ptr @spmv_csr_TID_47d25e19e5df3ee8d78bfea55c199b3b, ptr @spmv_csr_TID_a6b7a18a547f7ab5cfbea819d389bdc0], section "llvm.metadata"

attributes #0 = { convergent }
