; ModuleID = 'heat.linked.ll'
source_filename = "llvm-link"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"

@llvm.used = appending global [18 x ptr] [ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsjJxdVtOJuFJ_4heat, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsjJxdVtOJuFJ_4heat, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb0_ECsjJxdVtOJuFJ_4heat, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb1_ECsjJxdVtOJuFJ_4heat, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb0_ECsjJxdVtOJuFJ_4heat, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb1_ECsjJxdVtOJuFJ_4heat, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treedEB4_, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treefEB4_, ptr @axpy_TID_3fc06621bd6818d242ab6ebb348aa2e3, ptr @axpy_TID_f4f35e72a208196f784432629df34d58, ptr @copy_TID_6bc8b1ae90f394206fd5d246d8f6f54f, ptr @copy_TID_f400e0671c254a85fea60f8f618b7ca9, ptr @laplace5_TID_12f0c378c8981ecb4ca1d419eaee3861, ptr @laplace5_TID_8b4bc57cb81f2c45b4d2dd28736e2ff2, ptr @laplace5_unchecked_TID_3bc56ccfd68b89df9ecaae4e1da24627, ptr @laplace5_unchecked_TID_b6a58728f4dc245f5f2f9bb9bc75b5b4, ptr @spmv_csr_TID_47d25e19e5df3ee8d78bfea55c199b3b, ptr @spmv_csr_TID_a6b7a18a547f7ab5cfbea819d389bdc0], section "llvm.metadata"

; Function Attrs: convergent nounwind memory(argmem: read, inaccessiblemem: write)
define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsjJxdVtOJuFJ_4heat(ptr nofree readonly captures(none) %v0, i64 %v1, ptr nofree readonly captures(none) %v2, i64 %v3, ptr nofree readonly captures(none) %v4, i64 %v5, ptr nofree readonly captures(none) %v6, i64 %v7, i64 %v8, i64 %v9) #0 {
entry:
  %v24 = add i64 %v8, 1
  %v26.not = icmp ult i64 %v24, %v1
  br i1 %v26.not, label %bb1, label %bb15

bb1:                                              ; preds = %entry
  %v29 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v24
  %v30 = load i32, ptr %v29, align 4
  %v31 = zext i32 %v30 to i64
  %v32 = icmp ult i64 %v8, %v1
  br i1 %v32, label %bb3, label %bb16

bb3:                                              ; preds = %bb1
  %v34 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v8
  %v35 = load i32, ptr %v34, align 4
  %v36 = zext i32 %v35 to i64
  %v37 = add i64 %v9, %v36
  %v40.not4 = icmp ult i64 %v37, %v31
  br i1 %v40.not4, label %bb5, label %bb15

bb5:                                              ; preds = %bb3, %bb11
  %v396 = phi i64 [ %v59, %bb11 ], [ %v37, %bb3 ]
  %v385 = phi double [ %0, %bb11 ], [ 0.000000e+00, %bb3 ]
  %v43 = icmp ult i64 %v396, %v5
  br i1 %v43, label %bb7, label %bb17

bb7:                                              ; preds = %bb5
  %v45 = getelementptr inbounds nuw [8 x i8], ptr %v4, i64 %v396
  %v46 = load double, ptr %v45, align 8
  %v48 = icmp ult i64 %v396, %v3
  br i1 %v48, label %bb9, label %bb18

bb9:                                              ; preds = %bb7
  %v50 = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v396
  %v51 = load i32, ptr %v50, align 4
  %v52 = zext i32 %v51 to i64
  %v54 = icmp ugt i64 %v7, %v52
  br i1 %v54, label %bb11, label %bb19

bb11:                                             ; preds = %bb9
  %v56 = getelementptr inbounds nuw [8 x i8], ptr %v6, i64 %v52
  %v57 = load double, ptr %v56, align 8
  %0 = tail call double @llvm.fma.f64(double %v46, double %v57, double %v385)
  %v59 = add nuw nsw i64 %v396, 32
  %v40.not = icmp ult i64 %v59, %v31
  br i1 %v40.not, label %bb5, label %bb15

bb15:                                             ; preds = %bb11, %bb3, %entry
  %v60 = phi double [ 0.000000e+00, %entry ], [ 0.000000e+00, %bb3 ], [ %0, %bb11 ]
  ret double %v60

bb16:                                             ; preds = %bb1
  tail call void @llvm.trap() #12
  unreachable

bb17:                                             ; preds = %bb5
  tail call void @llvm.trap() #12
  unreachable

bb18:                                             ; preds = %bb7
  tail call void @llvm.trap() #12
  unreachable

bb19:                                             ; preds = %bb9
  tail call void @llvm.trap() #12
  unreachable
}

; Function Attrs: convergent nounwind memory(argmem: read, inaccessiblemem: write)
define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsjJxdVtOJuFJ_4heat(ptr nofree readonly captures(none) %v0, i64 %v1, ptr nofree readonly captures(none) %v2, i64 %v3, ptr nofree readonly captures(none) %v4, i64 %v5, ptr nofree readonly captures(none) %v6, i64 %v7, i64 %v8, i64 %v9) #0 {
entry:
  %v24 = add i64 %v8, 1
  %v26.not = icmp ult i64 %v24, %v1
  br i1 %v26.not, label %bb1, label %bb15

bb1:                                              ; preds = %entry
  %v29 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v24
  %v30 = load i32, ptr %v29, align 4
  %v31 = zext i32 %v30 to i64
  %v32 = icmp ult i64 %v8, %v1
  br i1 %v32, label %bb3, label %bb16

bb3:                                              ; preds = %bb1
  %v34 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v8
  %v35 = load i32, ptr %v34, align 4
  %v36 = zext i32 %v35 to i64
  %v37 = add i64 %v9, %v36
  %v40.not4 = icmp ult i64 %v37, %v31
  br i1 %v40.not4, label %bb5, label %bb15

bb5:                                              ; preds = %bb3, %bb11
  %v396 = phi i64 [ %v59, %bb11 ], [ %v37, %bb3 ]
  %v385 = phi float [ %0, %bb11 ], [ 0.000000e+00, %bb3 ]
  %v43 = icmp ult i64 %v396, %v5
  br i1 %v43, label %bb7, label %bb17

bb7:                                              ; preds = %bb5
  %v45 = getelementptr inbounds nuw [4 x i8], ptr %v4, i64 %v396
  %v46 = load float, ptr %v45, align 4
  %v48 = icmp ult i64 %v396, %v3
  br i1 %v48, label %bb9, label %bb18

bb9:                                              ; preds = %bb7
  %v50 = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v396
  %v51 = load i32, ptr %v50, align 4
  %v52 = zext i32 %v51 to i64
  %v54 = icmp ugt i64 %v7, %v52
  br i1 %v54, label %bb11, label %bb19

bb11:                                             ; preds = %bb9
  %v56 = getelementptr inbounds nuw [4 x i8], ptr %v6, i64 %v52
  %v57 = load float, ptr %v56, align 4
  %0 = tail call float @llvm.fma.f32(float %v46, float %v57, float %v385)
  %v59 = add nuw nsw i64 %v396, 32
  %v40.not = icmp ult i64 %v59, %v31
  br i1 %v40.not, label %bb5, label %bb15

bb15:                                             ; preds = %bb11, %bb3, %entry
  %v60 = phi float [ 0.000000e+00, %entry ], [ 0.000000e+00, %bb3 ], [ %0, %bb11 ]
  ret float %v60

bb16:                                             ; preds = %bb1
  tail call void @llvm.trap() #12
  unreachable

bb17:                                             ; preds = %bb5
  tail call void @llvm.trap() #12
  unreachable

bb18:                                             ; preds = %bb7
  tail call void @llvm.trap() #12
  unreachable

bb19:                                             ; preds = %bb9
  tail call void @llvm.trap() #12
  unreachable
}

; Function Attrs: convergent nounwind memory(argmem: read, inaccessiblemem: write)
define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb0_ECsjJxdVtOJuFJ_4heat(i64 %v0, double %v1, ptr nofree readonly captures(none) %v2, i64 %v3, i64 %v4, i64 %v5) #0 {
entry:
  %v13 = mul i64 %v4, %v0
  %v14 = add i64 %v13, %v5
  %v41 = icmp ult i64 %v14, %v3
  br i1 %v41, label %bb23, label %bb40

bb1:                                              ; preds = %bb23
  %v15 = add i64 %v14, -1
  %v46 = icmp ult i64 %v15, %v3
  br i1 %v46, label %bb27, label %bb40

bb3:                                              ; preds = %bb23, %bb27
  %v16 = phi double [ %v49, %bb27 ], [ 0.000000e+00, %bb23 ]
  %v17 = add i64 %v5, 1
  %v18.not = icmp ult i64 %v17, %v0
  br i1 %v18.not, label %bb4, label %bb6

bb4:                                              ; preds = %bb3
  %v20 = add nuw i64 %v14, 1
  %v51 = icmp ult i64 %v20, %v3
  br i1 %v51, label %bb31, label %bb40

bb6:                                              ; preds = %bb3, %bb31
  %v21 = phi double [ %v54, %bb31 ], [ 0.000000e+00, %bb3 ]
  %v22.not = icmp eq i64 %v4, 0
  br i1 %v22.not, label %bb9, label %bb7

bb7:                                              ; preds = %bb6
  %v24 = sub i64 %v14, %v0
  %v56 = icmp ult i64 %v24, %v3
  br i1 %v56, label %bb35, label %bb40

bb9:                                              ; preds = %bb6, %bb35
  %v25 = phi double [ %v59, %bb35 ], [ 0.000000e+00, %bb6 ]
  %v26 = add i64 %v4, 1
  %v27.not = icmp ult i64 %v26, %v0
  br i1 %v27.not, label %bb10, label %bb12

bb10:                                             ; preds = %bb9
  %v29 = add i64 %v14, %v0
  %v61 = icmp ult i64 %v29, %v3
  br i1 %v61, label %bb39, label %bb40

bb12:                                             ; preds = %bb9, %bb39
  %v30 = phi double [ %v64, %bb39 ], [ 0.000000e+00, %bb9 ]
  %v4.i = fmul contract double %v44, 4.000000e+00
  %v4.i1 = fsub contract double %v4.i, %v16
  %v4.i2 = fsub contract double %v4.i1, %v21
  %v4.i3 = fsub contract double %v4.i2, %v25
  %v4.i4 = fsub contract double %v4.i3, %v30
  %v4.i5 = fmul contract double %v1, %v4.i4
  ret double %v4.i5

bb23:                                             ; preds = %entry
  %v43 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v14
  %v44 = load double, ptr %v43, align 8
  %v38.not = icmp eq i64 %v5, 0
  br i1 %v38.not, label %bb3, label %bb1

bb27:                                             ; preds = %bb1
  %v48 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v15
  %v49 = load double, ptr %v48, align 8
  br label %bb3

bb31:                                             ; preds = %bb4
  %v53 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v20
  %v54 = load double, ptr %v53, align 8
  br label %bb6

bb35:                                             ; preds = %bb7
  %v58 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v24
  %v59 = load double, ptr %v58, align 8
  br label %bb9

bb39:                                             ; preds = %bb10
  %v63 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v29
  %v64 = load double, ptr %v63, align 8
  br label %bb12

bb40:                                             ; preds = %bb10, %bb7, %bb4, %bb1, %entry
  tail call void @llvm.trap() #12
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read)
define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb1_ECsjJxdVtOJuFJ_4heat(i64 %v0, double %v1, ptr nofree readonly captures(none) %v2, i64 %v3, i64 %v4, i64 %v5) #1 {
entry:
  %v13 = mul i64 %v4, %v0
  %v14 = add i64 %v13, %v5
  %v43 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v14
  %v44 = load double, ptr %v43, align 8
  %v38.not = icmp eq i64 %v5, 0
  br i1 %v38.not, label %bb3, label %bb1

bb1:                                              ; preds = %entry
  %v48 = getelementptr i8, ptr %v43, i64 -8
  %v49 = load double, ptr %v48, align 8
  br label %bb3

bb3:                                              ; preds = %entry, %bb1
  %v16 = phi double [ %v49, %bb1 ], [ 0.000000e+00, %entry ]
  %v17 = add i64 %v5, 1
  %v18.not = icmp ult i64 %v17, %v0
  br i1 %v18.not, label %bb4, label %bb6

bb4:                                              ; preds = %bb3
  %v53 = getelementptr i8, ptr %v43, i64 8
  %v54 = load double, ptr %v53, align 8
  br label %bb6

bb6:                                              ; preds = %bb3, %bb4
  %v21 = phi double [ %v54, %bb4 ], [ 0.000000e+00, %bb3 ]
  %v22.not = icmp eq i64 %v4, 0
  br i1 %v22.not, label %bb9, label %bb7

bb7:                                              ; preds = %bb6
  %v24 = sub i64 %v14, %v0
  %v58 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v24
  %v59 = load double, ptr %v58, align 8
  br label %bb9

bb9:                                              ; preds = %bb6, %bb7
  %v25 = phi double [ %v59, %bb7 ], [ 0.000000e+00, %bb6 ]
  %v26 = add i64 %v4, 1
  %v27.not = icmp ult i64 %v26, %v0
  br i1 %v27.not, label %bb10, label %bb12

bb10:                                             ; preds = %bb9
  %v63 = getelementptr [8 x i8], ptr %v43, i64 %v0
  %v64 = load double, ptr %v63, align 8
  br label %bb12

bb12:                                             ; preds = %bb9, %bb10
  %v30 = phi double [ %v64, %bb10 ], [ 0.000000e+00, %bb9 ]
  %v4.i = fmul contract double %v44, 4.000000e+00
  %v4.i1 = fsub contract double %v4.i, %v16
  %v4.i2 = fsub contract double %v4.i1, %v21
  %v4.i3 = fsub contract double %v4.i2, %v25
  %v4.i4 = fsub contract double %v4.i3, %v30
  %v4.i5 = fmul contract double %v1, %v4.i4
  ret double %v4.i5
}

; Function Attrs: convergent nounwind memory(argmem: read, inaccessiblemem: write)
define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb0_ECsjJxdVtOJuFJ_4heat(i64 %v0, float %v1, ptr nofree readonly captures(none) %v2, i64 %v3, i64 %v4, i64 %v5) #0 {
entry:
  %v13 = mul i64 %v4, %v0
  %v14 = add i64 %v13, %v5
  %v41 = icmp ult i64 %v14, %v3
  br i1 %v41, label %bb23, label %bb40

bb1:                                              ; preds = %bb23
  %v15 = add i64 %v14, -1
  %v46 = icmp ult i64 %v15, %v3
  br i1 %v46, label %bb27, label %bb40

bb3:                                              ; preds = %bb23, %bb27
  %v16 = phi float [ %v49, %bb27 ], [ 0.000000e+00, %bb23 ]
  %v17 = add i64 %v5, 1
  %v18.not = icmp ult i64 %v17, %v0
  br i1 %v18.not, label %bb4, label %bb6

bb4:                                              ; preds = %bb3
  %v20 = add nuw i64 %v14, 1
  %v51 = icmp ult i64 %v20, %v3
  br i1 %v51, label %bb31, label %bb40

bb6:                                              ; preds = %bb3, %bb31
  %v21 = phi float [ %v54, %bb31 ], [ 0.000000e+00, %bb3 ]
  %v22.not = icmp eq i64 %v4, 0
  br i1 %v22.not, label %bb9, label %bb7

bb7:                                              ; preds = %bb6
  %v24 = sub i64 %v14, %v0
  %v56 = icmp ult i64 %v24, %v3
  br i1 %v56, label %bb35, label %bb40

bb9:                                              ; preds = %bb6, %bb35
  %v25 = phi float [ %v59, %bb35 ], [ 0.000000e+00, %bb6 ]
  %v26 = add i64 %v4, 1
  %v27.not = icmp ult i64 %v26, %v0
  br i1 %v27.not, label %bb10, label %bb12

bb10:                                             ; preds = %bb9
  %v29 = add i64 %v14, %v0
  %v61 = icmp ult i64 %v29, %v3
  br i1 %v61, label %bb39, label %bb40

bb12:                                             ; preds = %bb9, %bb39
  %v30 = phi float [ %v64, %bb39 ], [ 0.000000e+00, %bb9 ]
  %v4.i = fmul contract float %v44, 4.000000e+00
  %v4.i1 = fsub contract float %v4.i, %v16
  %v4.i2 = fsub contract float %v4.i1, %v21
  %v4.i3 = fsub contract float %v4.i2, %v25
  %v4.i4 = fsub contract float %v4.i3, %v30
  %v4.i5 = fmul contract float %v1, %v4.i4
  ret float %v4.i5

bb23:                                             ; preds = %entry
  %v43 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v14
  %v44 = load float, ptr %v43, align 4
  %v38.not = icmp eq i64 %v5, 0
  br i1 %v38.not, label %bb3, label %bb1

bb27:                                             ; preds = %bb1
  %v48 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v15
  %v49 = load float, ptr %v48, align 4
  br label %bb3

bb31:                                             ; preds = %bb4
  %v53 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v20
  %v54 = load float, ptr %v53, align 4
  br label %bb6

bb35:                                             ; preds = %bb7
  %v58 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v24
  %v59 = load float, ptr %v58, align 4
  br label %bb9

bb39:                                             ; preds = %bb10
  %v63 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v29
  %v64 = load float, ptr %v63, align 4
  br label %bb12

bb40:                                             ; preds = %bb10, %bb7, %bb4, %bb1, %entry
  tail call void @llvm.trap() #12
  unreachable
}

; Function Attrs: mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read)
define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb1_ECsjJxdVtOJuFJ_4heat(i64 %v0, float %v1, ptr nofree readonly captures(none) %v2, i64 %v3, i64 %v4, i64 %v5) #1 {
entry:
  %v13 = mul i64 %v4, %v0
  %v14 = add i64 %v13, %v5
  %v43 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v14
  %v44 = load float, ptr %v43, align 4
  %v38.not = icmp eq i64 %v5, 0
  br i1 %v38.not, label %bb3, label %bb1

bb1:                                              ; preds = %entry
  %v48 = getelementptr i8, ptr %v43, i64 -4
  %v49 = load float, ptr %v48, align 4
  br label %bb3

bb3:                                              ; preds = %entry, %bb1
  %v16 = phi float [ %v49, %bb1 ], [ 0.000000e+00, %entry ]
  %v17 = add i64 %v5, 1
  %v18.not = icmp ult i64 %v17, %v0
  br i1 %v18.not, label %bb4, label %bb6

bb4:                                              ; preds = %bb3
  %v53 = getelementptr i8, ptr %v43, i64 4
  %v54 = load float, ptr %v53, align 4
  br label %bb6

bb6:                                              ; preds = %bb3, %bb4
  %v21 = phi float [ %v54, %bb4 ], [ 0.000000e+00, %bb3 ]
  %v22.not = icmp eq i64 %v4, 0
  br i1 %v22.not, label %bb9, label %bb7

bb7:                                              ; preds = %bb6
  %v24 = sub i64 %v14, %v0
  %v58 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v24
  %v59 = load float, ptr %v58, align 4
  br label %bb9

bb9:                                              ; preds = %bb6, %bb7
  %v25 = phi float [ %v59, %bb7 ], [ 0.000000e+00, %bb6 ]
  %v26 = add i64 %v4, 1
  %v27.not = icmp ult i64 %v26, %v0
  br i1 %v27.not, label %bb10, label %bb12

bb10:                                             ; preds = %bb9
  %v63 = getelementptr [4 x i8], ptr %v43, i64 %v0
  %v64 = load float, ptr %v63, align 4
  br label %bb12

bb12:                                             ; preds = %bb9, %bb10
  %v30 = phi float [ %v64, %bb10 ], [ 0.000000e+00, %bb9 ]
  %v4.i = fmul contract float %v44, 4.000000e+00
  %v4.i1 = fsub contract float %v4.i, %v16
  %v4.i2 = fsub contract float %v4.i1, %v21
  %v4.i3 = fsub contract float %v4.i2, %v25
  %v4.i4 = fsub contract float %v4.i3, %v30
  %v4.i5 = fmul contract float %v1, %v4.i4
  ret float %v4.i5
}

; Function Attrs: convergent nounwind
define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treedEB4_(double %v0) #2 {
entry:
  %v4.i = bitcast double %v0 to i64
  %v5.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i, i32 16, i32 -1) #13
  %v6.i = bitcast i64 %v5.i to double
  %v4.i13 = fadd contract double %v0, %v6.i
  %v4.i1 = bitcast double %v4.i13 to i64
  %v5.i2 = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i1, i32 8, i32 -1) #13
  %v6.i3 = bitcast i64 %v5.i2 to double
  %v4.i14 = fadd contract double %v4.i13, %v6.i3
  %v4.i4 = bitcast double %v4.i14 to i64
  %v5.i5 = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i4, i32 4, i32 -1) #13
  %v6.i6 = bitcast i64 %v5.i5 to double
  %v4.i15 = fadd contract double %v4.i14, %v6.i6
  %v4.i7 = bitcast double %v4.i15 to i64
  %v5.i8 = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i7, i32 2, i32 -1) #13
  %v6.i9 = bitcast i64 %v5.i8 to double
  %v4.i16 = fadd contract double %v4.i15, %v6.i9
  %v4.i10 = bitcast double %v4.i16 to i64
  %v5.i11 = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i10, i32 1, i32 -1) #13
  %v6.i12 = bitcast i64 %v5.i11 to double
  %v4.i17 = fadd contract double %v4.i16, %v6.i12
  ret double %v4.i17
}

; Function Attrs: convergent norecurse nounwind memory(inaccessiblemem: readwrite)
define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treefEB4_(float %v0) #3 {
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

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @axpy_TID_3fc06621bd6818d242ab6ebb348aa2e3(double %v0, ptr noalias nofree nonnull readonly align 8 captures(none) %v1, i64 %v2, ptr nofree captures(address_is_null) %v3, i64 %v4) #4 {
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
  %v27.i = icmp ult i64 %v22.i.i, %v4
  %or.cond1.not.i = select i1 %.v18.i.i, i1 %v27.i, i1 false
  %v30.i = getelementptr inbounds [8 x i8], ptr %v3, i64 %v22.i.i
  %v412.i = icmp ne ptr %v3, null
  %v41.i = select i1 %or.cond1.not.i, i1 %v412.i, i1 false
  br i1 %v41.i, label %bb2.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpydECsjJxdVtOJuFJ_4heat.exit

bb2.i:                                            ; preds = %entry
  %v19.i = icmp ult i64 %v22.i.i, %v2
  br i1 %v19.i, label %bb4.i, label %bb16.i

bb4.i:                                            ; preds = %bb2.i
  %v21.i = getelementptr inbounds [8 x i8], ptr %v1, i64 %v22.i.i
  %v22.i = load double, ptr %v21.i, align 8
  %v23.i = load double, ptr %v30.i, align 8
  %0 = tail call double @llvm.fma.f64(double %v0, double %v22.i, double %v23.i)
  store double %0, ptr %v30.i, align 8
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpydECsjJxdVtOJuFJ_4heat.exit

bb16.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #12
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpydECsjJxdVtOJuFJ_4heat.exit: ; preds = %entry, %bb4.i
  ret void
}

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @axpy_TID_f4f35e72a208196f784432629df34d58(float %v0, ptr noalias nofree nonnull readonly align 4 captures(none) %v1, i64 %v2, ptr nofree captures(address_is_null) %v3, i64 %v4) #4 {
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
  %v27.i = icmp ult i64 %v22.i.i, %v4
  %or.cond1.not.i = select i1 %.v18.i.i, i1 %v27.i, i1 false
  %v30.i = getelementptr inbounds [4 x i8], ptr %v3, i64 %v22.i.i
  %v412.i = icmp ne ptr %v3, null
  %v41.i = select i1 %or.cond1.not.i, i1 %v412.i, i1 false
  br i1 %v41.i, label %bb2.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpyfECsjJxdVtOJuFJ_4heat.exit

bb2.i:                                            ; preds = %entry
  %v19.i = icmp ult i64 %v22.i.i, %v2
  br i1 %v19.i, label %bb4.i, label %bb16.i

bb4.i:                                            ; preds = %bb2.i
  %v21.i = getelementptr inbounds [4 x i8], ptr %v1, i64 %v22.i.i
  %v22.i = load float, ptr %v21.i, align 4
  %v23.i = load float, ptr %v30.i, align 4
  %0 = tail call float @llvm.fma.f32(float %v0, float %v22.i, float %v23.i)
  store float %0, ptr %v30.i, align 4
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpyfECsjJxdVtOJuFJ_4heat.exit

bb16.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #12
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpyfECsjJxdVtOJuFJ_4heat.exit: ; preds = %entry, %bb4.i
  ret void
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
  br i1 %v37.i, label %bb2.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsjJxdVtOJuFJ_4heat.exit

bb2.i:                                            ; preds = %entry
  %v17.i = icmp ult i64 %v22.i.i, %v1
  br i1 %v17.i, label %bb4.i, label %bb15.i

bb4.i:                                            ; preds = %bb2.i
  %v19.i = getelementptr inbounds [8 x i8], ptr %v0, i64 %v22.i.i
  %v20.i = load double, ptr %v19.i, align 8
  store double %v20.i, ptr %v26.i, align 8
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsjJxdVtOJuFJ_4heat.exit

bb15.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #12
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsjJxdVtOJuFJ_4heat.exit: ; preds = %entry, %bb4.i
  ret void
}

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @copy_TID_f400e0671c254a85fea60f8f618b7ca9(ptr noalias nofree nonnull readonly align 4 captures(none) %v0, i64 %v1, ptr nofree writeonly captures(address_is_null) %v2, i64 %v3) #4 {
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
  %v26.i = getelementptr inbounds [4 x i8], ptr %v2, i64 %v22.i.i
  %v372.i = icmp ne ptr %v2, null
  %v37.i = select i1 %or.cond1.not.i, i1 %v372.i, i1 false
  br i1 %v37.i, label %bb2.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsjJxdVtOJuFJ_4heat.exit

bb2.i:                                            ; preds = %entry
  %v17.i = icmp ult i64 %v22.i.i, %v1
  br i1 %v17.i, label %bb4.i, label %bb15.i

bb4.i:                                            ; preds = %bb2.i
  %v19.i = getelementptr inbounds [4 x i8], ptr %v0, i64 %v22.i.i
  %v20.i = load float, ptr %v19.i, align 4
  store float %v20.i, ptr %v26.i, align 4
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsjJxdVtOJuFJ_4heat.exit

bb15.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #12
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsjJxdVtOJuFJ_4heat.exit: ; preds = %entry, %bb4.i
  ret void
}

; Function Attrs: convergent nounwind memory(write, argmem: readwrite, target_mem: none)
define ptx_kernel void @laplace5_TID_12f0c378c8981ecb4ca1d419eaee3861(i32 %v0, double %v1, ptr noalias nofree nonnull readonly align 8 captures(none) %v2, i64 %v3, ptr nofree writeonly captures(address) %v4, i64 %v5, i32 %v6) #5 {
entry:
  %v19.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #12
  %v40.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #12
  %narrow.i = mul nuw nsw i32 %v19.i, %v40.i
  %v43.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.y() #12
  %narrow1.i = add nuw nsw i32 %narrow.i, %v43.i
  %v45.i = zext nneg i32 %narrow1.i to i64
  %v46.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #12
  %v47.i = zext nneg i32 %v46.i to i64
  %v48.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #12
  %v49.i = zext nneg i32 %v48.i to i64
  %v50.i = mul nuw nsw i64 %v47.i, %v49.i
  %v51.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v52.i = zext nneg i32 %v51.i to i64
  %v53.i = add nuw nsw i64 %v50.i, %v52.i
  %v6.i.i = zext i32 %v6 to i64
  %v7.i.i = icmp eq i32 %v6, 0
  br i1 %v7.i.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5dECsjJxdVtOJuFJ_4heat.exit, label %bb23.i.i

bb3.i.i:                                          ; preds = %bb23.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #12
  %v17.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #12
  %v18.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.y() #12
  %v72.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #12
  %v19.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #12
  %v20.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v73.i.i = zext nneg i32 %v72.i.i to i64
  %v74.i.i = zext nneg i32 %v19.i.i to i64
  %v75.i.i = zext nneg i32 %v20.i.i to i64
  %v81.i.i = mul nuw nsw i64 %v73.i.i, %v74.i.i
  %v82.i.i = add nuw nsw i64 %v81.i.i, %v75.i.i
  %v22.not.i.i.not = icmp samesign ult i64 %v82.i.i, %v6.i.i
  br i1 %v22.not.i.i.not, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5dECsjJxdVtOJuFJ_4heat.exit

bb23.i.i:                                         ; preds = %entry
  %v55.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #12
  %v56.i.i = icmp ne i32 %v55.i.i, 1
  %v57.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #12
  %v58.i.i = icmp ne i32 %v57.i.i, 1
  %v59.not.i.i = or i1 %v56.i.i, %v58.i.i
  br i1 %v59.not.i.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5dECsjJxdVtOJuFJ_4heat.exit, label %bb3.i.i

bb5.i:                                            ; preds = %bb3.i.i
  %narrow.i.i = mul nuw nsw i32 %v13.i.i, %v17.i.i
  %narrow2.i.i = add nuw nsw i32 %narrow.i.i, %v18.i.i
  %v70.i.i = zext nneg i32 %narrow2.i.i to i64
  %v10.i = and i64 %v82.i.i, 4294967295
  %0 = lshr i64 %v82.i.i, 32
  %v9.i = or i64 %0, %v70.i.i
  %v22.i = mul nuw nsw i64 %v9.i, %v6.i.i
  %v23.i = add nuw nsw i64 %v22.i, %v10.i
  %v30.i = getelementptr inbounds nuw [8 x i8], ptr %v4, i64 %v23.i
  %v26.not.i = icmp uge i64 %v23.i, %v5
  %v29.i.not18 = icmp eq ptr %v4, null
  %v29.i.not = select i1 %v26.not.i, i1 true, i1 %v29.i.not18
  br i1 %v29.i.not, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5dECsjJxdVtOJuFJ_4heat.exit, label %bb6.i

bb6.i:                                            ; preds = %bb5.i
  %v35.i = zext i32 %v0 to i64
  %v13.i4 = mul nuw nsw i64 %v45.i, %v35.i
  %v14.i = add nuw nsw i64 %v13.i4, %v53.i
  %v41.i = icmp ult i64 %v14.i, %v3
  br i1 %v41.i, label %bb23.i, label %bb40.i

bb1.i:                                            ; preds = %bb23.i
  %v48.i7 = getelementptr i8, ptr %v43.i5, i64 -8
  %v49.i8 = load double, ptr %v48.i7, align 8
  br label %bb3.i9

bb3.i9:                                           ; preds = %bb1.i, %bb23.i
  %v16.i = phi double [ %v49.i8, %bb1.i ], [ 0.000000e+00, %bb23.i ]
  %v17.i = add nuw nsw i64 %v53.i, 1
  %v18.not.i = icmp samesign ult i64 %v17.i, %v35.i
  br i1 %v18.not.i, label %bb4.i, label %bb6.i10

bb4.i:                                            ; preds = %bb3.i9
  %v20.i = add nuw nsw i64 %v14.i, 1
  %v51.i14 = icmp ult i64 %v20.i, %v3
  br i1 %v51.i14, label %bb31.i, label %bb40.i

bb6.i10:                                          ; preds = %bb31.i, %bb3.i9
  %v21.i = phi double [ %v54.i, %bb31.i ], [ 0.000000e+00, %bb3.i9 ]
  %v22.not.i = icmp eq i32 %narrow1.i, 0
  br i1 %v22.not.i, label %bb9.i, label %bb7.i

bb7.i:                                            ; preds = %bb6.i10
  %v24.i = sub nsw i64 %v14.i, %v35.i
  %v56.i = icmp ult i64 %v24.i, %v3
  br i1 %v56.i, label %bb35.i, label %bb40.i

bb9.i:                                            ; preds = %bb35.i, %bb6.i10
  %v25.i = phi double [ %v59.i, %bb35.i ], [ 0.000000e+00, %bb6.i10 ]
  %v26.i11 = add nuw nsw i64 %v45.i, 1
  %v27.not.i = icmp samesign ult i64 %v26.i11, %v35.i
  br i1 %v27.not.i, label %bb10.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb0_ECsjJxdVtOJuFJ_4heat.exit

bb10.i:                                           ; preds = %bb9.i
  %v29.i13 = add nuw nsw i64 %v14.i, %v35.i
  %v61.i = icmp ult i64 %v29.i13, %v3
  br i1 %v61.i, label %bb39.i, label %bb40.i

bb23.i:                                           ; preds = %bb6.i
  %v43.i5 = getelementptr [8 x i8], ptr %v2, i64 %v14.i
  %v44.i = load double, ptr %v43.i5, align 8
  %v38.not.i = icmp eq i64 %v53.i, 0
  br i1 %v38.not.i, label %bb3.i9, label %bb1.i

bb31.i:                                           ; preds = %bb4.i
  %v53.i15 = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v20.i
  %v54.i = load double, ptr %v53.i15, align 8
  br label %bb6.i10

bb35.i:                                           ; preds = %bb7.i
  %v58.i = getelementptr inbounds [8 x i8], ptr %v2, i64 %v24.i
  %v59.i = load double, ptr %v58.i, align 8
  br label %bb9.i

bb39.i:                                           ; preds = %bb10.i
  %v63.i = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v29.i13
  %v64.i = load double, ptr %v63.i, align 8
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb0_ECsjJxdVtOJuFJ_4heat.exit

bb40.i:                                           ; preds = %bb10.i, %bb7.i, %bb4.i, %bb6.i
  tail call void @llvm.trap() #12
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb0_ECsjJxdVtOJuFJ_4heat.exit: ; preds = %bb9.i, %bb39.i
  %v30.i12 = phi double [ %v64.i, %bb39.i ], [ 0.000000e+00, %bb9.i ]
  %v4.i.i = fmul contract double %v44.i, 4.000000e+00
  %v4.i1.i = fsub contract double %v4.i.i, %v16.i
  %v4.i2.i = fsub contract double %v4.i1.i, %v21.i
  %v4.i3.i = fsub contract double %v4.i2.i, %v25.i
  %v4.i4.i = fsub contract double %v4.i3.i, %v30.i12
  %v4.i5.i = fmul contract double %v1, %v4.i4.i
  store double %v4.i5.i, ptr %v30.i, align 8
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5dECsjJxdVtOJuFJ_4heat.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5dECsjJxdVtOJuFJ_4heat.exit: ; preds = %entry, %bb23.i.i, %bb3.i.i, %bb5.i, %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb0_ECsjJxdVtOJuFJ_4heat.exit
  ret void
}

; Function Attrs: convergent nounwind memory(write, argmem: readwrite, target_mem: none)
define ptx_kernel void @laplace5_TID_8b4bc57cb81f2c45b4d2dd28736e2ff2(i32 %v0, float %v1, ptr noalias nofree nonnull readonly align 4 captures(none) %v2, i64 %v3, ptr nofree writeonly captures(address) %v4, i64 %v5, i32 %v6) #5 {
entry:
  %v19.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #12
  %v40.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #12
  %narrow.i = mul nuw nsw i32 %v19.i, %v40.i
  %v43.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.y() #12
  %narrow1.i = add nuw nsw i32 %narrow.i, %v43.i
  %v45.i = zext nneg i32 %narrow1.i to i64
  %v46.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #12
  %v47.i = zext nneg i32 %v46.i to i64
  %v48.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #12
  %v49.i = zext nneg i32 %v48.i to i64
  %v50.i = mul nuw nsw i64 %v47.i, %v49.i
  %v51.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v52.i = zext nneg i32 %v51.i to i64
  %v53.i = add nuw nsw i64 %v50.i, %v52.i
  %v6.i.i = zext i32 %v6 to i64
  %v7.i.i = icmp eq i32 %v6, 0
  br i1 %v7.i.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5fECsjJxdVtOJuFJ_4heat.exit, label %bb23.i.i

bb3.i.i:                                          ; preds = %bb23.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #12
  %v17.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #12
  %v18.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.y() #12
  %v72.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #12
  %v19.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #12
  %v20.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v73.i.i = zext nneg i32 %v72.i.i to i64
  %v74.i.i = zext nneg i32 %v19.i.i to i64
  %v75.i.i = zext nneg i32 %v20.i.i to i64
  %v81.i.i = mul nuw nsw i64 %v73.i.i, %v74.i.i
  %v82.i.i = add nuw nsw i64 %v81.i.i, %v75.i.i
  %v22.not.i.i.not = icmp samesign ult i64 %v82.i.i, %v6.i.i
  br i1 %v22.not.i.i.not, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5fECsjJxdVtOJuFJ_4heat.exit

bb23.i.i:                                         ; preds = %entry
  %v55.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #12
  %v56.i.i = icmp ne i32 %v55.i.i, 1
  %v57.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #12
  %v58.i.i = icmp ne i32 %v57.i.i, 1
  %v59.not.i.i = or i1 %v56.i.i, %v58.i.i
  br i1 %v59.not.i.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5fECsjJxdVtOJuFJ_4heat.exit, label %bb3.i.i

bb5.i:                                            ; preds = %bb3.i.i
  %narrow.i.i = mul nuw nsw i32 %v13.i.i, %v17.i.i
  %narrow2.i.i = add nuw nsw i32 %narrow.i.i, %v18.i.i
  %v70.i.i = zext nneg i32 %narrow2.i.i to i64
  %v10.i = and i64 %v82.i.i, 4294967295
  %0 = lshr i64 %v82.i.i, 32
  %v9.i = or i64 %0, %v70.i.i
  %v22.i = mul nuw nsw i64 %v9.i, %v6.i.i
  %v23.i = add nuw nsw i64 %v22.i, %v10.i
  %v30.i = getelementptr inbounds nuw [4 x i8], ptr %v4, i64 %v23.i
  %v26.not.i = icmp uge i64 %v23.i, %v5
  %v29.i.not18 = icmp eq ptr %v4, null
  %v29.i.not = select i1 %v26.not.i, i1 true, i1 %v29.i.not18
  br i1 %v29.i.not, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5fECsjJxdVtOJuFJ_4heat.exit, label %bb6.i

bb6.i:                                            ; preds = %bb5.i
  %v35.i = zext i32 %v0 to i64
  %v13.i4 = mul nuw nsw i64 %v45.i, %v35.i
  %v14.i = add nuw nsw i64 %v13.i4, %v53.i
  %v41.i = icmp ult i64 %v14.i, %v3
  br i1 %v41.i, label %bb23.i, label %bb40.i

bb1.i:                                            ; preds = %bb23.i
  %v48.i7 = getelementptr i8, ptr %v43.i5, i64 -4
  %v49.i8 = load float, ptr %v48.i7, align 4
  br label %bb3.i9

bb3.i9:                                           ; preds = %bb1.i, %bb23.i
  %v16.i = phi float [ %v49.i8, %bb1.i ], [ 0.000000e+00, %bb23.i ]
  %v17.i = add nuw nsw i64 %v53.i, 1
  %v18.not.i = icmp samesign ult i64 %v17.i, %v35.i
  br i1 %v18.not.i, label %bb4.i, label %bb6.i10

bb4.i:                                            ; preds = %bb3.i9
  %v20.i = add nuw nsw i64 %v14.i, 1
  %v51.i14 = icmp ult i64 %v20.i, %v3
  br i1 %v51.i14, label %bb31.i, label %bb40.i

bb6.i10:                                          ; preds = %bb31.i, %bb3.i9
  %v21.i = phi float [ %v54.i, %bb31.i ], [ 0.000000e+00, %bb3.i9 ]
  %v22.not.i = icmp eq i32 %narrow1.i, 0
  br i1 %v22.not.i, label %bb9.i, label %bb7.i

bb7.i:                                            ; preds = %bb6.i10
  %v24.i = sub nsw i64 %v14.i, %v35.i
  %v56.i = icmp ult i64 %v24.i, %v3
  br i1 %v56.i, label %bb35.i, label %bb40.i

bb9.i:                                            ; preds = %bb35.i, %bb6.i10
  %v25.i = phi float [ %v59.i, %bb35.i ], [ 0.000000e+00, %bb6.i10 ]
  %v26.i11 = add nuw nsw i64 %v45.i, 1
  %v27.not.i = icmp samesign ult i64 %v26.i11, %v35.i
  br i1 %v27.not.i, label %bb10.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb0_ECsjJxdVtOJuFJ_4heat.exit

bb10.i:                                           ; preds = %bb9.i
  %v29.i13 = add nuw nsw i64 %v14.i, %v35.i
  %v61.i = icmp ult i64 %v29.i13, %v3
  br i1 %v61.i, label %bb39.i, label %bb40.i

bb23.i:                                           ; preds = %bb6.i
  %v43.i5 = getelementptr [4 x i8], ptr %v2, i64 %v14.i
  %v44.i = load float, ptr %v43.i5, align 4
  %v38.not.i = icmp eq i64 %v53.i, 0
  br i1 %v38.not.i, label %bb3.i9, label %bb1.i

bb31.i:                                           ; preds = %bb4.i
  %v53.i15 = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v20.i
  %v54.i = load float, ptr %v53.i15, align 4
  br label %bb6.i10

bb35.i:                                           ; preds = %bb7.i
  %v58.i = getelementptr inbounds [4 x i8], ptr %v2, i64 %v24.i
  %v59.i = load float, ptr %v58.i, align 4
  br label %bb9.i

bb39.i:                                           ; preds = %bb10.i
  %v63.i = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v29.i13
  %v64.i = load float, ptr %v63.i, align 4
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb0_ECsjJxdVtOJuFJ_4heat.exit

bb40.i:                                           ; preds = %bb10.i, %bb7.i, %bb4.i, %bb6.i
  tail call void @llvm.trap() #12
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb0_ECsjJxdVtOJuFJ_4heat.exit: ; preds = %bb9.i, %bb39.i
  %v30.i12 = phi float [ %v64.i, %bb39.i ], [ 0.000000e+00, %bb9.i ]
  %v4.i.i = fmul contract float %v44.i, 4.000000e+00
  %v4.i1.i = fsub contract float %v4.i.i, %v16.i
  %v4.i2.i = fsub contract float %v4.i1.i, %v21.i
  %v4.i3.i = fsub contract float %v4.i2.i, %v25.i
  %v4.i4.i = fsub contract float %v4.i3.i, %v30.i12
  %v4.i5.i = fmul contract float %v1, %v4.i4.i
  store float %v4.i5.i, ptr %v30.i, align 4
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5fECsjJxdVtOJuFJ_4heat.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8laplace5fECsjJxdVtOJuFJ_4heat.exit: ; preds = %entry, %bb23.i.i, %bb3.i.i, %bb5.i, %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb0_ECsjJxdVtOJuFJ_4heat.exit
  ret void
}

; Function Attrs: convergent mustprogress nofree norecurse nosync nounwind willreturn memory(write, argmem: readwrite, inaccessiblemem: none, target_mem: none)
define ptx_kernel void @laplace5_unchecked_TID_3bc56ccfd68b89df9ecaae4e1da24627(i32 %v0, double %v1, ptr noalias nofree nonnull readonly align 8 captures(none) %v2, i64 %v3, ptr nofree writeonly captures(address) %v4, i64 %v5, i32 %v6) #6 {
entry:
  %v19.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #12
  %v40.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #12
  %narrow.i = mul nuw nsw i32 %v19.i, %v40.i
  %v43.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.y() #12
  %narrow1.i = add nuw nsw i32 %narrow.i, %v43.i
  %v45.i = zext nneg i32 %narrow1.i to i64
  %v46.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #12
  %v47.i = zext nneg i32 %v46.i to i64
  %v48.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #12
  %v49.i = zext nneg i32 %v48.i to i64
  %v50.i = mul nuw nsw i64 %v47.i, %v49.i
  %v51.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v52.i = zext nneg i32 %v51.i to i64
  %v53.i = add nuw nsw i64 %v50.i, %v52.i
  %v6.i = zext i32 %v6 to i64
  %v7.i = icmp eq i32 %v6, 0
  br i1 %v7.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckeddECsjJxdVtOJuFJ_4heat.exit, label %bb23.i

bb3.i1:                                           ; preds = %bb23.i
  %v13.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #12
  %v17.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #12
  %v18.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.y() #12
  %v72.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #12
  %v19.i3 = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #12
  %v20.i4 = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v73.i = zext nneg i32 %v72.i to i64
  %v74.i = zext nneg i32 %v19.i3 to i64
  %v75.i = zext nneg i32 %v20.i4 to i64
  %v81.i = mul nuw nsw i64 %v73.i, %v74.i
  %v82.i = add nuw nsw i64 %v81.i, %v75.i
  %v22.not.i.not = icmp samesign ult i64 %v82.i, %v6.i
  br i1 %v22.not.i.not, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckeddECsjJxdVtOJuFJ_4heat.exit

bb23.i:                                           ; preds = %entry
  %v55.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #12
  %v56.i = icmp ne i32 %v55.i, 1
  %v57.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #12
  %v58.i = icmp ne i32 %v57.i, 1
  %v59.not.i = or i1 %v56.i, %v58.i
  br i1 %v59.not.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckeddECsjJxdVtOJuFJ_4heat.exit, label %bb3.i1

bb5.i:                                            ; preds = %bb3.i1
  %narrow.i2 = mul nuw nsw i32 %v13.i, %v17.i
  %narrow2.i = add nuw nsw i32 %narrow.i2, %v18.i
  %v70.i = zext nneg i32 %narrow2.i to i64
  %v10.i = and i64 %v82.i, 4294967295
  %0 = lshr i64 %v82.i, 32
  %v9.i = or i64 %0, %v70.i
  %v22.i = mul nuw nsw i64 %v9.i, %v6.i
  %v23.i = add nuw nsw i64 %v22.i, %v10.i
  %v30.i = getelementptr inbounds nuw [8 x i8], ptr %v4, i64 %v23.i
  %v26.not.i = icmp uge i64 %v23.i, %v5
  %v29.i.not29 = icmp eq ptr %v4, null
  %v29.i.not = select i1 %v26.not.i, i1 true, i1 %v29.i.not29
  br i1 %v29.i.not, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckeddECsjJxdVtOJuFJ_4heat.exit, label %bb6.i

bb6.i:                                            ; preds = %bb5.i
  %v35.i = zext i32 %v0 to i64
  %v13.i14 = mul nuw nsw i64 %v45.i, %v35.i
  %v14.i = add nuw nsw i64 %v13.i14, %v53.i
  %v43.i15 = getelementptr inbounds nuw [8 x i8], ptr %v2, i64 %v14.i
  %v44.i = load double, ptr %v43.i15, align 8
  %v38.not.i = icmp eq i64 %v53.i, 0
  br i1 %v38.not.i, label %bb3.i18, label %bb1.i

bb1.i:                                            ; preds = %bb6.i
  %v48.i16 = getelementptr i8, ptr %v43.i15, i64 -8
  %v49.i17 = load double, ptr %v48.i16, align 8
  br label %bb3.i18

bb3.i18:                                          ; preds = %bb1.i, %bb6.i
  %v16.i = phi double [ %v49.i17, %bb1.i ], [ 0.000000e+00, %bb6.i ]
  %v17.i19 = add nuw nsw i64 %v53.i, 1
  %v18.not.i = icmp samesign ult i64 %v17.i19, %v35.i
  br i1 %v18.not.i, label %bb4.i, label %bb6.i20

bb4.i:                                            ; preds = %bb3.i18
  %v53.i26 = getelementptr i8, ptr %v43.i15, i64 8
  %v54.i = load double, ptr %v53.i26, align 8
  br label %bb6.i20

bb6.i20:                                          ; preds = %bb4.i, %bb3.i18
  %v21.i = phi double [ %v54.i, %bb4.i ], [ 0.000000e+00, %bb3.i18 ]
  %v22.not.i21 = icmp eq i32 %narrow1.i, 0
  br i1 %v22.not.i21, label %bb9.i, label %bb7.i

bb7.i:                                            ; preds = %bb6.i20
  %v24.i22 = sub nsw i64 %v14.i, %v35.i
  %v58.i23 = getelementptr inbounds [8 x i8], ptr %v2, i64 %v24.i22
  %v59.i = load double, ptr %v58.i23, align 8
  br label %bb9.i

bb9.i:                                            ; preds = %bb7.i, %bb6.i20
  %v25.i = phi double [ %v59.i, %bb7.i ], [ 0.000000e+00, %bb6.i20 ]
  %v26.i24 = add nuw nsw i64 %v45.i, 1
  %v27.not.i = icmp samesign ult i64 %v26.i24, %v35.i
  br i1 %v27.not.i, label %bb10.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb1_ECsjJxdVtOJuFJ_4heat.exit

bb10.i:                                           ; preds = %bb9.i
  %v63.i = getelementptr [8 x i8], ptr %v43.i15, i64 %v35.i
  %v64.i = load double, ptr %v63.i, align 8
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb1_ECsjJxdVtOJuFJ_4heat.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb1_ECsjJxdVtOJuFJ_4heat.exit: ; preds = %bb9.i, %bb10.i
  %v30.i25 = phi double [ %v64.i, %bb10.i ], [ 0.000000e+00, %bb9.i ]
  %v4.i.i = fmul contract double %v44.i, 4.000000e+00
  %v4.i1.i = fsub contract double %v4.i.i, %v16.i
  %v4.i2.i = fsub contract double %v4.i1.i, %v21.i
  %v4.i3.i = fsub contract double %v4.i2.i, %v25.i
  %v4.i4.i = fsub contract double %v4.i3.i, %v30.i25
  %v4.i5.i = fmul contract double %v1, %v4.i4.i
  store double %v4.i5.i, ptr %v30.i, align 8
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckeddECsjJxdVtOJuFJ_4heat.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckeddECsjJxdVtOJuFJ_4heat.exit: ; preds = %entry, %bb23.i, %bb3.i1, %bb5.i, %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5dKb1_ECsjJxdVtOJuFJ_4heat.exit
  ret void
}

; Function Attrs: convergent mustprogress nofree norecurse nosync nounwind willreturn memory(write, argmem: readwrite, inaccessiblemem: none, target_mem: none)
define ptx_kernel void @laplace5_unchecked_TID_b6a58728f4dc245f5f2f9bb9bc75b5b4(i32 %v0, float %v1, ptr noalias nofree nonnull readonly align 4 captures(none) %v2, i64 %v3, ptr nofree writeonly captures(address) %v4, i64 %v5, i32 %v6) #6 {
entry:
  %v19.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #12
  %v40.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #12
  %narrow.i = mul nuw nsw i32 %v19.i, %v40.i
  %v43.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.y() #12
  %narrow1.i = add nuw nsw i32 %narrow.i, %v43.i
  %v45.i = zext nneg i32 %narrow1.i to i64
  %v46.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #12
  %v47.i = zext nneg i32 %v46.i to i64
  %v48.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #12
  %v49.i = zext nneg i32 %v48.i to i64
  %v50.i = mul nuw nsw i64 %v47.i, %v49.i
  %v51.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v52.i = zext nneg i32 %v51.i to i64
  %v53.i = add nuw nsw i64 %v50.i, %v52.i
  %v6.i = zext i32 %v6 to i64
  %v7.i = icmp eq i32 %v6, 0
  br i1 %v7.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckedfECsjJxdVtOJuFJ_4heat.exit, label %bb23.i

bb3.i1:                                           ; preds = %bb23.i
  %v13.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #12
  %v17.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #12
  %v18.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.y() #12
  %v72.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #12
  %v19.i3 = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #12
  %v20.i4 = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v73.i = zext nneg i32 %v72.i to i64
  %v74.i = zext nneg i32 %v19.i3 to i64
  %v75.i = zext nneg i32 %v20.i4 to i64
  %v81.i = mul nuw nsw i64 %v73.i, %v74.i
  %v82.i = add nuw nsw i64 %v81.i, %v75.i
  %v22.not.i.not = icmp samesign ult i64 %v82.i, %v6.i
  br i1 %v22.not.i.not, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckedfECsjJxdVtOJuFJ_4heat.exit

bb23.i:                                           ; preds = %entry
  %v55.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #12
  %v56.i = icmp ne i32 %v55.i, 1
  %v57.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #12
  %v58.i = icmp ne i32 %v57.i, 1
  %v59.not.i = or i1 %v56.i, %v58.i
  br i1 %v59.not.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckedfECsjJxdVtOJuFJ_4heat.exit, label %bb3.i1

bb5.i:                                            ; preds = %bb3.i1
  %narrow.i2 = mul nuw nsw i32 %v13.i, %v17.i
  %narrow2.i = add nuw nsw i32 %narrow.i2, %v18.i
  %v70.i = zext nneg i32 %narrow2.i to i64
  %v10.i = and i64 %v82.i, 4294967295
  %0 = lshr i64 %v82.i, 32
  %v9.i = or i64 %0, %v70.i
  %v22.i = mul nuw nsw i64 %v9.i, %v6.i
  %v23.i = add nuw nsw i64 %v22.i, %v10.i
  %v30.i = getelementptr inbounds nuw [4 x i8], ptr %v4, i64 %v23.i
  %v26.not.i = icmp uge i64 %v23.i, %v5
  %v29.i.not29 = icmp eq ptr %v4, null
  %v29.i.not = select i1 %v26.not.i, i1 true, i1 %v29.i.not29
  br i1 %v29.i.not, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckedfECsjJxdVtOJuFJ_4heat.exit, label %bb6.i

bb6.i:                                            ; preds = %bb5.i
  %v35.i = zext i32 %v0 to i64
  %v13.i14 = mul nuw nsw i64 %v45.i, %v35.i
  %v14.i = add nuw nsw i64 %v13.i14, %v53.i
  %v43.i15 = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v14.i
  %v44.i = load float, ptr %v43.i15, align 4
  %v38.not.i = icmp eq i64 %v53.i, 0
  br i1 %v38.not.i, label %bb3.i18, label %bb1.i

bb1.i:                                            ; preds = %bb6.i
  %v48.i16 = getelementptr i8, ptr %v43.i15, i64 -4
  %v49.i17 = load float, ptr %v48.i16, align 4
  br label %bb3.i18

bb3.i18:                                          ; preds = %bb1.i, %bb6.i
  %v16.i = phi float [ %v49.i17, %bb1.i ], [ 0.000000e+00, %bb6.i ]
  %v17.i19 = add nuw nsw i64 %v53.i, 1
  %v18.not.i = icmp samesign ult i64 %v17.i19, %v35.i
  br i1 %v18.not.i, label %bb4.i, label %bb6.i20

bb4.i:                                            ; preds = %bb3.i18
  %v53.i26 = getelementptr i8, ptr %v43.i15, i64 4
  %v54.i = load float, ptr %v53.i26, align 4
  br label %bb6.i20

bb6.i20:                                          ; preds = %bb4.i, %bb3.i18
  %v21.i = phi float [ %v54.i, %bb4.i ], [ 0.000000e+00, %bb3.i18 ]
  %v22.not.i21 = icmp eq i32 %narrow1.i, 0
  br i1 %v22.not.i21, label %bb9.i, label %bb7.i

bb7.i:                                            ; preds = %bb6.i20
  %v24.i22 = sub nsw i64 %v14.i, %v35.i
  %v58.i23 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v24.i22
  %v59.i = load float, ptr %v58.i23, align 4
  br label %bb9.i

bb9.i:                                            ; preds = %bb7.i, %bb6.i20
  %v25.i = phi float [ %v59.i, %bb7.i ], [ 0.000000e+00, %bb6.i20 ]
  %v26.i24 = add nuw nsw i64 %v45.i, 1
  %v27.not.i = icmp samesign ult i64 %v26.i24, %v35.i
  br i1 %v27.not.i, label %bb10.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb1_ECsjJxdVtOJuFJ_4heat.exit

bb10.i:                                           ; preds = %bb9.i
  %v63.i = getelementptr [4 x i8], ptr %v43.i15, i64 %v35.i
  %v64.i = load float, ptr %v63.i, align 4
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb1_ECsjJxdVtOJuFJ_4heat.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb1_ECsjJxdVtOJuFJ_4heat.exit: ; preds = %bb9.i, %bb10.i
  %v30.i25 = phi float [ %v64.i, %bb10.i ], [ 0.000000e+00, %bb9.i ]
  %v4.i.i = fmul contract float %v44.i, 4.000000e+00
  %v4.i1.i = fsub contract float %v4.i.i, %v16.i
  %v4.i2.i = fsub contract float %v4.i1.i, %v21.i
  %v4.i3.i = fsub contract float %v4.i2.i, %v25.i
  %v4.i4.i = fsub contract float %v4.i3.i, %v30.i25
  %v4.i5.i = fmul contract float %v1, %v4.i4.i
  store float %v4.i5.i, ptr %v30.i, align 4
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckedfECsjJxdVtOJuFJ_4heat.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18laplace5_uncheckedfECsjJxdVtOJuFJ_4heat.exit: ; preds = %entry, %bb23.i, %bb3.i1, %bb5.i, %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_stencil5fKb1_ECsjJxdVtOJuFJ_4heat.exit
  ret void
}

; Function Attrs: convergent nounwind
define ptx_kernel void @spmv_csr_TID_47d25e19e5df3ee8d78bfea55c199b3b(ptr noalias nofree nonnull readonly align 4 captures(none) %v0, i64 %v1, ptr noalias nofree nonnull readonly align 4 captures(none) %v2, i64 %v3, ptr noalias nofree nonnull readonly align 8 captures(none) %v4, i64 %v5, ptr noalias nofree nonnull readonly align 8 captures(none) %v6, i64 %v7, ptr nofree writeonly captures(none) %v8, i64 %v9) #2 {
entry:
  %v2.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #12
  %v3.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #12
  %v4.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v9.i.i = zext nneg i32 %v2.i.i to i64
  %v10.i.i = zext nneg i32 %v3.i.i to i64
  %v17.i.i = mul nuw nsw i64 %v9.i.i, %v10.i.i
  %v11.i.i = zext nneg i32 %v4.i.i to i64
  %v18.i.i = add nuw nsw i64 %v17.i.i, %v11.i.i
  %v4.i1.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #12
  %v6.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #12
  %v5.i.i = icmp eq i32 %v4.i1.i, 1
  %v7.i.i = icmp eq i32 %v6.i.i, 1
  %v8.not.not.i.i = and i1 %v5.i.i, %v7.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #12
  %v14.i.i = icmp eq i32 %v13.i.i, 1
  %v15.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #12
  %v16.i.i = icmp eq i32 %v15.i.i, 1
  %v17.i2.i = and i1 %v14.i.i, %v16.i.i
  %.v18.i.i = and i1 %v8.not.not.i.i, %v17.i2.i
  %v22.i.i = select i1 %.v18.i.i, i64 %v18.i.i, i64 -1
  %v30.i = lshr i64 %v22.i.i, 5
  %v31.i = and i64 %v22.i.i, 31
  %v24.i = add nuw nsw i64 %v30.i, 1
  %v26.not.i = icmp ult i64 %v24.i, %v1
  br i1 %v26.not.i, label %bb1.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsjJxdVtOJuFJ_4heat.exit

bb1.i:                                            ; preds = %entry
  %v29.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v24.i
  %v30.i1 = load i32, ptr %v29.i, align 4
  %v31.i2 = zext i32 %v30.i1 to i64
  %v34.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v30.i
  %v35.i = load i32, ptr %v34.i, align 4
  %v36.i = zext i32 %v35.i to i64
  %v37.i = add nuw nsw i64 %v31.i, %v36.i
  %v40.not4.i = icmp samesign ult i64 %v37.i, %v31.i2
  br i1 %v40.not4.i, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsjJxdVtOJuFJ_4heat.exit

bb5.i:                                            ; preds = %bb1.i, %bb11.i
  %v396.i = phi i64 [ %v59.i, %bb11.i ], [ %v37.i, %bb1.i ]
  %v385.i = phi double [ %0, %bb11.i ], [ 0.000000e+00, %bb1.i ]
  %v43.i = icmp ult i64 %v396.i, %v5
  br i1 %v43.i, label %bb7.i, label %bb17.i

bb7.i:                                            ; preds = %bb5.i
  %v45.i4 = getelementptr inbounds nuw [8 x i8], ptr %v4, i64 %v396.i
  %v46.i5 = load double, ptr %v45.i4, align 8
  %v48.i = icmp ult i64 %v396.i, %v3
  br i1 %v48.i, label %bb9.i, label %bb18.i

bb9.i:                                            ; preds = %bb7.i
  %v50.i = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v396.i
  %v51.i = load i32, ptr %v50.i, align 4
  %v52.i = zext i32 %v51.i to i64
  %v54.i = icmp ugt i64 %v7, %v52.i
  br i1 %v54.i, label %bb11.i, label %bb19.i

bb11.i:                                           ; preds = %bb9.i
  %v56.i = getelementptr inbounds nuw [8 x i8], ptr %v6, i64 %v52.i
  %v57.i = load double, ptr %v56.i, align 8
  %0 = tail call double @llvm.fma.f64(double %v46.i5, double %v57.i, double %v385.i)
  %v59.i = add nuw nsw i64 %v396.i, 32
  %v40.not.i = icmp samesign ult i64 %v59.i, %v31.i2
  br i1 %v40.not.i, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsjJxdVtOJuFJ_4heat.exit

bb17.i:                                           ; preds = %bb5.i
  tail call void @llvm.trap() #12
  unreachable

bb18.i:                                           ; preds = %bb7.i
  tail call void @llvm.trap() #12
  unreachable

bb19.i:                                           ; preds = %bb9.i
  tail call void @llvm.trap() #12
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsjJxdVtOJuFJ_4heat.exit: ; preds = %bb11.i, %entry, %bb1.i
  %v60.i = phi double [ 0.000000e+00, %entry ], [ 0.000000e+00, %bb1.i ], [ %0, %bb11.i ]
  %v4.i.i6 = bitcast double %v60.i to i64
  %v5.i.i7 = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i.i6, i32 16, i32 -1) #13
  %v6.i.i8 = bitcast i64 %v5.i.i7 to double
  %v4.i13.i = fadd contract double %v60.i, %v6.i.i8
  %v4.i1.i9 = bitcast double %v4.i13.i to i64
  %v5.i2.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i1.i9, i32 8, i32 -1) #13
  %v6.i3.i = bitcast i64 %v5.i2.i to double
  %v4.i14.i = fadd contract double %v4.i13.i, %v6.i3.i
  %v4.i4.i = bitcast double %v4.i14.i to i64
  %v5.i5.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i4.i, i32 4, i32 -1) #13
  %v6.i6.i = bitcast i64 %v5.i5.i to double
  %v4.i15.i = fadd contract double %v4.i14.i, %v6.i6.i
  %v4.i7.i = bitcast double %v4.i15.i to i64
  %v5.i8.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i7.i, i32 2, i32 -1) #13
  %v6.i9.i = bitcast i64 %v5.i8.i to double
  %v4.i16.i = fadd contract double %v4.i15.i, %v6.i9.i
  %v4.i10.i = bitcast double %v4.i16.i to i64
  %v5.i11.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i10.i, i32 1, i32 -1) #13
  %v47.i = icmp ne i64 %v31.i, 0
  %v42.i = icmp uge i64 %v30.i, %v9
  %or.cond.i = select i1 %v47.i, i1 true, i1 %v42.i
  br i1 %or.cond.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrdECsjJxdVtOJuFJ_4heat.exit, label %bb3.i

bb3.i:                                            ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsjJxdVtOJuFJ_4heat.exit
  %v45.i = getelementptr inbounds nuw [8 x i8], ptr %v8, i64 %v30.i
  %v6.i12.i = bitcast i64 %v5.i11.i to double
  %v4.i17.i = fadd contract double %v4.i16.i, %v6.i12.i
  store double %v4.i17.i, ptr %v45.i, align 8
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrdECsjJxdVtOJuFJ_4heat.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrdECsjJxdVtOJuFJ_4heat.exit: ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsjJxdVtOJuFJ_4heat.exit, %bb3.i
  ret void
}

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: readwrite)
define ptx_kernel void @spmv_csr_TID_a6b7a18a547f7ab5cfbea819d389bdc0(ptr noalias nofree nonnull readonly align 4 captures(none) %v0, i64 %v1, ptr noalias nofree nonnull readonly align 4 captures(none) %v2, i64 %v3, ptr noalias nofree nonnull readonly align 4 captures(none) %v4, i64 %v5, ptr noalias nofree nonnull readonly align 4 captures(none) %v6, i64 %v7, ptr nofree writeonly captures(none) %v8, i64 %v9) #7 {
entry:
  %v2.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #12
  %v3.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #12
  %v4.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #12
  %v9.i = zext nneg i32 %v2.i to i64
  %v10.i = zext nneg i32 %v3.i to i64
  %v17.i = mul nuw nsw i64 %v9.i, %v10.i
  %v11.i = zext nneg i32 %v4.i to i64
  %v18.i = add nuw nsw i64 %v17.i, %v11.i
  %v4.i1 = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #12
  %v6.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #12
  %v5.i = icmp eq i32 %v4.i1, 1
  %v7.i = icmp eq i32 %v6.i, 1
  %v8.not.not.i = and i1 %v5.i, %v7.i
  %v13.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #12
  %v14.i = icmp eq i32 %v13.i, 1
  %v15.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #12
  %v16.i = icmp eq i32 %v15.i, 1
  %v17.i2 = and i1 %v14.i, %v16.i
  %.v18.i = and i1 %v8.not.not.i, %v17.i2
  %v22.i = select i1 %.v18.i, i64 %v18.i, i64 -1
  %v30.i = lshr i64 %v22.i, 5
  %v31.i = and i64 %v22.i, 31
  %v24.i = add nuw nsw i64 %v30.i, 1
  %v26.not.i = icmp ult i64 %v24.i, %v1
  br i1 %v26.not.i, label %bb1.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsjJxdVtOJuFJ_4heat.exit

bb1.i:                                            ; preds = %entry
  %v29.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v24.i
  %v30.i3 = load i32, ptr %v29.i, align 4
  %v31.i4 = zext i32 %v30.i3 to i64
  %v34.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v30.i
  %v35.i = load i32, ptr %v34.i, align 4
  %v36.i = zext i32 %v35.i to i64
  %v37.i = add nuw nsw i64 %v31.i, %v36.i
  %v40.not4.i = icmp samesign ult i64 %v37.i, %v31.i4
  br i1 %v40.not4.i, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsjJxdVtOJuFJ_4heat.exit

bb5.i:                                            ; preds = %bb1.i, %bb11.i
  %v396.i = phi i64 [ %v59.i, %bb11.i ], [ %v37.i, %bb1.i ]
  %v385.i = phi float [ %0, %bb11.i ], [ 0.000000e+00, %bb1.i ]
  %v43.i = icmp ult i64 %v396.i, %v5
  br i1 %v43.i, label %bb7.i, label %bb17.i

bb7.i:                                            ; preds = %bb5.i
  %v45.i6 = getelementptr inbounds nuw [4 x i8], ptr %v4, i64 %v396.i
  %v46.i7 = load float, ptr %v45.i6, align 4
  %v48.i = icmp ult i64 %v396.i, %v3
  br i1 %v48.i, label %bb9.i, label %bb18.i

bb9.i:                                            ; preds = %bb7.i
  %v50.i = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v396.i
  %v51.i = load i32, ptr %v50.i, align 4
  %v52.i = zext i32 %v51.i to i64
  %v54.i = icmp ugt i64 %v7, %v52.i
  br i1 %v54.i, label %bb11.i, label %bb19.i

bb11.i:                                           ; preds = %bb9.i
  %v56.i = getelementptr inbounds nuw [4 x i8], ptr %v6, i64 %v52.i
  %v57.i = load float, ptr %v56.i, align 4
  %0 = tail call float @llvm.fma.f32(float %v46.i7, float %v57.i, float %v385.i)
  %v59.i = add nuw nsw i64 %v396.i, 32
  %v40.not.i = icmp samesign ult i64 %v59.i, %v31.i4
  br i1 %v40.not.i, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsjJxdVtOJuFJ_4heat.exit

bb17.i:                                           ; preds = %bb5.i
  tail call void @llvm.trap() #12
  unreachable

bb18.i:                                           ; preds = %bb7.i
  tail call void @llvm.trap() #12
  unreachable

bb19.i:                                           ; preds = %bb9.i
  tail call void @llvm.trap() #12
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsjJxdVtOJuFJ_4heat.exit: ; preds = %bb11.i, %entry, %bb1.i
  %v60.i = phi float [ 0.000000e+00, %entry ], [ 0.000000e+00, %bb1.i ], [ %0, %bb11.i ]
  %v4.i.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v60.i, i32 16, i32 31) #12
  %v4.i5.i = fadd contract float %v60.i, %v4.i.i
  %v4.i1.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i5.i, i32 8, i32 31) #12
  %v4.i6.i = fadd contract float %v4.i5.i, %v4.i1.i
  %v4.i2.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i6.i, i32 4, i32 31) #12
  %v4.i7.i = fadd contract float %v4.i6.i, %v4.i2.i
  %v4.i3.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i7.i, i32 2, i32 31) #12
  %v4.i8.i = fadd contract float %v4.i7.i, %v4.i3.i
  %v4.i4.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i8.i, i32 1, i32 31) #12
  %v47.i = icmp ne i64 %v31.i, 0
  %v42.i = icmp uge i64 %v30.i, %v9
  %or.cond.i = select i1 %v47.i, i1 true, i1 %v42.i
  br i1 %or.cond.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrfECsjJxdVtOJuFJ_4heat.exit, label %bb3.i

bb3.i:                                            ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsjJxdVtOJuFJ_4heat.exit
  %v45.i = getelementptr inbounds nuw [4 x i8], ptr %v8, i64 %v30.i
  %v4.i9.i = fadd contract float %v4.i8.i, %v4.i4.i
  store float %v4.i9.i, ptr %v45.i, align 4
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrfECsjJxdVtOJuFJ_4heat.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrfECsjJxdVtOJuFJ_4heat.exit: ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsjJxdVtOJuFJ_4heat.exit, %bb3.i
  ret void
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 0, 2147483647) i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #8

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 1025) i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #8

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 0, 1024) i32 @llvm.nvvm.read.ptx.sreg.tid.x() #8

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 1025) i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #8

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 65536) i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #8

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 65) i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #8

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 65536) i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #8

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 0, 65535) i32 @llvm.nvvm.read.ptx.sreg.ctaid.y() #8

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 0, 1024) i32 @llvm.nvvm.read.ptx.sreg.tid.y() #8

; Function Attrs: cold noreturn nounwind memory(inaccessiblemem: write)
declare void @llvm.trap() #9

; Function Attrs: convergent nocallback nounwind memory(inaccessiblemem: readwrite)
declare float @llvm.nvvm.shfl.sync.bfly.f32(i32, float, i32, i32) #10

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fma.f32(float, float, float) #11

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fma.f64(double, double, double) #11

attributes #0 = { convergent nounwind memory(argmem: read, inaccessiblemem: write) "target-cpu"="sm_120a" }
attributes #1 = { mustprogress nofree norecurse nosync nounwind willreturn memory(argmem: read) "target-cpu"="sm_120a" }
attributes #2 = { convergent nounwind "target-cpu"="sm_120a" }
attributes #3 = { convergent norecurse nounwind memory(inaccessiblemem: readwrite) "target-cpu"="sm_120a" }
attributes #4 = { convergent nounwind memory(argmem: readwrite, inaccessiblemem: write) "target-cpu"="sm_120a" }
attributes #5 = { convergent nounwind memory(write, argmem: readwrite, target_mem: none) "target-cpu"="sm_120a" }
attributes #6 = { convergent mustprogress nofree norecurse nosync nounwind willreturn memory(write, argmem: readwrite, inaccessiblemem: none, target_mem: none) "target-cpu"="sm_120a" }
attributes #7 = { convergent nounwind memory(argmem: readwrite, inaccessiblemem: readwrite) "target-cpu"="sm_120a" }
attributes #8 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) "target-cpu"="sm_120a" }
attributes #9 = { cold noreturn nounwind memory(inaccessiblemem: write) "target-cpu"="sm_120a" }
attributes #10 = { convergent nocallback nounwind memory(inaccessiblemem: readwrite) "target-cpu"="sm_120a" }
attributes #11 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #12 = { convergent }
attributes #13 = { convergent nounwind }

!llvm.ident = !{!0}
!nvvmir.version = !{!1}

!0 = !{!"clang version 3.8.0 (tags/RELEASE_380/final)"}
!1 = !{i32 2, i32 0}
