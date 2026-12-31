; ModuleID = 'builtin.module'
source_filename = "spmv"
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
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrdECsedJFCrbyRUL_4spmv(ptr %v26, i64 %v27, ptr %v28, i64 %v29, ptr %v30, i64 %v31, ptr %v32, i64 %v33, ptr %v34, i64 %v35, ptr %v10) #0
  br label %bb1
bb1:
  ret void
}

define ptx_kernel void @spmv_csr_unchecked_TID_62268a2daebddd00c8c838b6419d6afc(ptr nonnull align 4 noalias %v0, i64 %v1, ptr nonnull align 4 noalias %v2, i64 %v3, ptr nonnull align 4 noalias %v4, i64 %v5, ptr nonnull align 4 noalias %v6, i64 %v7, ptr %v8, i64 %v9) #0 {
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
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18spmv_csr_uncheckedfECsedJFCrbyRUL_4spmv(ptr %v26, i64 %v27, ptr %v28, i64 %v29, ptr %v30, i64 %v31, ptr %v32, i64 %v33, ptr %v34, i64 %v35, ptr %v10) #0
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
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrfECsedJFCrbyRUL_4spmv(ptr %v26, i64 %v27, ptr %v28, i64 %v29, ptr %v30, i64 %v31, ptr %v32, i64 %v33, ptr %v34, i64 %v35, ptr %v10) #0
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
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsedJFCrbyRUL_4spmv(ptr %v11, i64 %v12, ptr %v13, i64 %v14, ptr %v4) #0
  br label %bb1
bb1:
  ret void
}

define ptx_kernel void @spmv_csr_unchecked_TID_0c3df21999b43ac8dc94b1b7dab3bbed(ptr nonnull align 4 noalias %v0, i64 %v1, ptr nonnull align 4 noalias %v2, i64 %v3, ptr nonnull align 8 noalias %v4, i64 %v5, ptr nonnull align 8 noalias %v6, i64 %v7, ptr %v8, i64 %v9) #0 {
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
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18spmv_csr_uncheckeddECsedJFCrbyRUL_4spmv(ptr %v26, i64 %v27, ptr %v28, i64 %v29, ptr %v30, i64 %v31, ptr %v32, i64 %v33, ptr %v34, i64 %v35, ptr %v10) #0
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
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsedJFCrbyRUL_4spmv(ptr %v11, i64 %v12, ptr %v13, i64 %v14, ptr %v4) #0
  br label %bb1
bb1:
  ret void
}

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrdECsedJFCrbyRUL_4spmv(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, ptr %v6, i64 %v7, ptr %v8, i64 %v9, ptr %v10) alwaysinline #0 {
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
  %v27 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsedJFCrbyRUL_4spmv(ptr %v26) #0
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
  %v40 = call double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsedJFCrbyRUL_4spmv(ptr %v32, i64 %v33, ptr %v34, i64 %v35, ptr %v36, i64 %v37, ptr %v38, i64 %v39, i64 %v30, i64 %v31) #0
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

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18spmv_csr_uncheckedfECsedJFCrbyRUL_4spmv(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, ptr %v6, i64 %v7, ptr %v8, i64 %v9, ptr %v10) alwaysinline #0 {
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
  %v27 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsedJFCrbyRUL_4spmv(ptr %v26) #0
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
  %v40 = call float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb1_ECsedJFCrbyRUL_4spmv(ptr %v32, i64 %v33, ptr %v34, i64 %v35, ptr %v36, i64 %v37, ptr %v38, i64 %v39, i64 %v30, i64 %v31) #0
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

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrfECsedJFCrbyRUL_4spmv(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, ptr %v6, i64 %v7, ptr %v8, i64 %v9, ptr %v10) alwaysinline #0 {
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
  %v27 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsedJFCrbyRUL_4spmv(ptr %v26) #0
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
  %v40 = call float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsedJFCrbyRUL_4spmv(ptr %v32, i64 %v33, ptr %v34, i64 %v35, ptr %v36, i64 %v37, ptr %v38, i64 %v39, i64 %v30, i64 %v31) #0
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

declare void @llvm.trap()

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsedJFCrbyRUL_4spmv(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4) alwaysinline #0 {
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
  %v12 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsedJFCrbyRUL_4spmv(ptr %v11) #0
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

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18spmv_csr_uncheckeddECsedJFCrbyRUL_4spmv(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, ptr %v6, i64 %v7, ptr %v8, i64 %v9, ptr %v10) alwaysinline #0 {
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
  %v27 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsedJFCrbyRUL_4spmv(ptr %v26) #0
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
  %v40 = call double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb1_ECsedJFCrbyRUL_4spmv(ptr %v32, i64 %v33, ptr %v34, i64 %v35, ptr %v36, i64 %v37, ptr %v38, i64 %v39, i64 %v30, i64 %v31) #0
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

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsedJFCrbyRUL_4spmv(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4) alwaysinline #0 {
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
  %v12 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsedJFCrbyRUL_4spmv(ptr %v11) #0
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

declare i32 @llvm.nvvm.read.ptx.sreg.ctaid.x()
declare i32 @llvm.nvvm.read.ptx.sreg.ntid.x()
declare i32 @llvm.nvvm.read.ptx.sreg.tid.x()

define i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsedJFCrbyRUL_4spmv(ptr %v0) alwaysinline #0 {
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
  %v20 = call i1 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal22one_dimensional_launchNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsedJFCrbyRUL_4spmv(ptr %v1) #0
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

define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsedJFCrbyRUL_4spmv(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, ptr %v6, i64 %v7, i64 %v8, i64 %v9) #0 {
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

define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb1_ECsedJFCrbyRUL_4spmv(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, ptr %v6, i64 %v7, i64 %v8, i64 %v9) #0 {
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
  br i1 %v27, label %bb9, label %bb1
bb1:
  %v28 = extractvalue { ptr, i64 } %v18, 0
  %v29 = getelementptr inbounds i32, ptr %v28, i64 %v24
  %v30 = load i32, ptr %v29, align 4
  %v31 = zext i32 %v30 to i64
  %v32 = icmp ult i64 %v22, %v25
  br i1 %v32, label %bb2, label %bb10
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
  %v38 = phi float [ 0.0, %bb3 ], [ %v58, %bb6 ]
  %v39 = phi i64 [ %v37, %bb3 ], [ %v59, %bb6 ]
  %v40 = icmp ult i64 %v39, %v31
  %v41 = xor i1 %v40, 1
  br i1 %v41, label %bb7, label %bb5
bb5:
  %v42 = extractvalue { ptr, i64 } %v20, 1
  %v43 = icmp ult i64 %v39, %v42
  %v44 = extractvalue { ptr, i64 } %v20, 0
  %v45 = getelementptr inbounds float, ptr %v44, i64 %v39
  %v46 = load float, ptr %v45, align 4
  %v47 = extractvalue { ptr, i64 } %v19, 1
  %v48 = icmp ult i64 %v39, %v47
  %v49 = extractvalue { ptr, i64 } %v19, 0
  %v50 = getelementptr inbounds i32, ptr %v49, i64 %v39
  %v51 = load i32, ptr %v50, align 4
  %v52 = zext i32 %v51 to i64
  %v53 = extractvalue { ptr, i64 } %v21, 1
  %v54 = icmp ult i64 %v52, %v53
  %v55 = extractvalue { ptr, i64 } %v21, 0
  %v56 = getelementptr inbounds float, ptr %v55, i64 %v52
  %v57 = load float, ptr %v56, align 4
  %v58 = call float @_f32_as_oxnum__Real___mul_add(float %v46, float %v57, float %v38) #0
  br label %bb6
bb6:
  %v59 = add i64 %v39, 32
  br label %bb4
bb7:
  br label %bb8
bb8:
  br label %bb9
bb9:
  %v60 = phi float [ 0.0, %bb0 ], [ %v38, %bb8 ]
  ret float %v60
bb10:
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

define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsedJFCrbyRUL_4spmv(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, ptr %v6, i64 %v7, i64 %v8, i64 %v9) #0 {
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

define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb1_ECsedJFCrbyRUL_4spmv(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4, i64 %v5, ptr %v6, i64 %v7, i64 %v8, i64 %v9) #0 {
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
  br i1 %v27, label %bb9, label %bb1
bb1:
  %v28 = extractvalue { ptr, i64 } %v18, 0
  %v29 = getelementptr inbounds i32, ptr %v28, i64 %v24
  %v30 = load i32, ptr %v29, align 4
  %v31 = zext i32 %v30 to i64
  %v32 = icmp ult i64 %v22, %v25
  br i1 %v32, label %bb2, label %bb10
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
  %v38 = phi double [ 0.0, %bb3 ], [ %v58, %bb6 ]
  %v39 = phi i64 [ %v37, %bb3 ], [ %v59, %bb6 ]
  %v40 = icmp ult i64 %v39, %v31
  %v41 = xor i1 %v40, 1
  br i1 %v41, label %bb7, label %bb5
bb5:
  %v42 = extractvalue { ptr, i64 } %v20, 1
  %v43 = icmp ult i64 %v39, %v42
  %v44 = extractvalue { ptr, i64 } %v20, 0
  %v45 = getelementptr inbounds double, ptr %v44, i64 %v39
  %v46 = load double, ptr %v45, align 8
  %v47 = extractvalue { ptr, i64 } %v19, 1
  %v48 = icmp ult i64 %v39, %v47
  %v49 = extractvalue { ptr, i64 } %v19, 0
  %v50 = getelementptr inbounds i32, ptr %v49, i64 %v39
  %v51 = load i32, ptr %v50, align 4
  %v52 = zext i32 %v51 to i64
  %v53 = extractvalue { ptr, i64 } %v21, 1
  %v54 = icmp ult i64 %v52, %v53
  %v55 = extractvalue { ptr, i64 } %v21, 0
  %v56 = getelementptr inbounds double, ptr %v55, i64 %v52
  %v57 = load double, ptr %v56, align 8
  %v58 = call double @_f64_as_oxnum__Real___mul_add(double %v46, double %v57, double %v38) #0
  br label %bb6
bb6:
  %v59 = add i64 %v39, 32
  br label %bb4
bb7:
  br label %bb8
bb8:
  br label %bb9
bb9:
  %v60 = phi double [ 0.0, %bb0 ], [ %v38, %bb8 ]
  ret double %v60
bb10:
  call void @llvm.trap() #0
  unreachable
}

declare i32 @llvm.nvvm.read.ptx.sreg.ntid.y()
declare i32 @llvm.nvvm.read.ptx.sreg.nctaid.y()
declare i32 @llvm.nvvm.read.ptx.sreg.ntid.z()
declare i32 @llvm.nvvm.read.ptx.sreg.nctaid.z()

define i1 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal22one_dimensional_launchNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsedJFCrbyRUL_4spmv(ptr %v0) alwaysinline #0 {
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


@llvm.used = appending global [12 x ptr] [ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsedJFCrbyRUL_4spmv, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb1_ECsedJFCrbyRUL_4spmv, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsedJFCrbyRUL_4spmv, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb1_ECsedJFCrbyRUL_4spmv, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treedEB4_, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treefEB4_, ptr @copy_TID_6bc8b1ae90f394206fd5d246d8f6f54f, ptr @copy_TID_f400e0671c254a85fea60f8f618b7ca9, ptr @spmv_csr_TID_47d25e19e5df3ee8d78bfea55c199b3b, ptr @spmv_csr_TID_a6b7a18a547f7ab5cfbea819d389bdc0, ptr @spmv_csr_unchecked_TID_0c3df21999b43ac8dc94b1b7dab3bbed, ptr @spmv_csr_unchecked_TID_62268a2daebddd00c8c838b6419d6afc], section "llvm.metadata"

attributes #0 = { convergent }
