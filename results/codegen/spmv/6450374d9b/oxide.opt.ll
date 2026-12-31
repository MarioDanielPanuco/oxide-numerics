; ModuleID = 'spmv.linked.ll'
source_filename = "llvm-link"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"

@llvm.used = appending global [12 x ptr] [ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsedJFCrbyRUL_4spmv, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb1_ECsedJFCrbyRUL_4spmv, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsedJFCrbyRUL_4spmv, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb1_ECsedJFCrbyRUL_4spmv, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treedEB4_, ptr @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treefEB4_, ptr @copy_TID_6bc8b1ae90f394206fd5d246d8f6f54f, ptr @copy_TID_f400e0671c254a85fea60f8f618b7ca9, ptr @spmv_csr_TID_47d25e19e5df3ee8d78bfea55c199b3b, ptr @spmv_csr_TID_a6b7a18a547f7ab5cfbea819d389bdc0, ptr @spmv_csr_unchecked_TID_0c3df21999b43ac8dc94b1b7dab3bbed, ptr @spmv_csr_unchecked_TID_62268a2daebddd00c8c838b6419d6afc], section "llvm.metadata"

; Function Attrs: convergent nounwind memory(argmem: read, inaccessiblemem: write)
define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsedJFCrbyRUL_4spmv(ptr nofree readonly captures(none) %v0, i64 %v1, ptr nofree readonly captures(none) %v2, i64 %v3, ptr nofree readonly captures(none) %v4, i64 %v5, ptr nofree readonly captures(none) %v6, i64 %v7, i64 %v8, i64 %v9) #0 {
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
  tail call void @llvm.trap() #10
  unreachable

bb17:                                             ; preds = %bb5
  tail call void @llvm.trap() #10
  unreachable

bb18:                                             ; preds = %bb7
  tail call void @llvm.trap() #10
  unreachable

bb19:                                             ; preds = %bb9
  tail call void @llvm.trap() #10
  unreachable
}

; Function Attrs: convergent nounwind memory(argmem: read, inaccessiblemem: write)
define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb1_ECsedJFCrbyRUL_4spmv(ptr nofree readonly captures(none) %v0, i64 %v1, ptr nofree readonly captures(none) %v2, i64 %v3, ptr nofree readonly captures(none) %v4, i64 %v5, ptr nofree readonly captures(none) %v6, i64 %v7, i64 %v8, i64 %v9) #0 {
entry:
  %v24 = add i64 %v8, 1
  %v26.not = icmp ult i64 %v24, %v1
  br i1 %v26.not, label %bb1, label %bb9

bb1:                                              ; preds = %entry
  %v29 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v24
  %v30 = load i32, ptr %v29, align 4
  %v31 = zext i32 %v30 to i64
  %v32 = icmp ult i64 %v8, %v1
  br i1 %v32, label %bb3, label %bb10

bb3:                                              ; preds = %bb1
  %v34 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v8
  %v35 = load i32, ptr %v34, align 4
  %v36 = zext i32 %v35 to i64
  %v37 = add i64 %v9, %v36
  %v40.not1 = icmp ult i64 %v37, %v31
  br i1 %v40.not1, label %bb5, label %bb9

bb5:                                              ; preds = %bb3, %bb5
  %v393 = phi i64 [ %v59, %bb5 ], [ %v37, %bb3 ]
  %v382 = phi double [ %0, %bb5 ], [ 0.000000e+00, %bb3 ]
  %v45 = getelementptr inbounds [8 x i8], ptr %v4, i64 %v393
  %v46 = load double, ptr %v45, align 8
  %v50 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v393
  %v51 = load i32, ptr %v50, align 4
  %v52 = zext i32 %v51 to i64
  %v56 = getelementptr inbounds nuw [8 x i8], ptr %v6, i64 %v52
  %v57 = load double, ptr %v56, align 8
  %0 = tail call double @llvm.fma.f64(double %v46, double %v57, double %v382)
  %v59 = add nuw nsw i64 %v393, 32
  %v40.not = icmp samesign ult i64 %v59, %v31
  br i1 %v40.not, label %bb5, label %bb9

bb9:                                              ; preds = %bb5, %bb3, %entry
  %v60 = phi double [ 0.000000e+00, %entry ], [ 0.000000e+00, %bb3 ], [ %0, %bb5 ]
  ret double %v60

bb10:                                             ; preds = %bb1
  tail call void @llvm.trap() #10
  unreachable
}

; Function Attrs: convergent nounwind memory(argmem: read, inaccessiblemem: write)
define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsedJFCrbyRUL_4spmv(ptr nofree readonly captures(none) %v0, i64 %v1, ptr nofree readonly captures(none) %v2, i64 %v3, ptr nofree readonly captures(none) %v4, i64 %v5, ptr nofree readonly captures(none) %v6, i64 %v7, i64 %v8, i64 %v9) #0 {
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
  tail call void @llvm.trap() #10
  unreachable

bb17:                                             ; preds = %bb5
  tail call void @llvm.trap() #10
  unreachable

bb18:                                             ; preds = %bb7
  tail call void @llvm.trap() #10
  unreachable

bb19:                                             ; preds = %bb9
  tail call void @llvm.trap() #10
  unreachable
}

; Function Attrs: convergent nounwind memory(argmem: read, inaccessiblemem: write)
define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb1_ECsedJFCrbyRUL_4spmv(ptr nofree readonly captures(none) %v0, i64 %v1, ptr nofree readonly captures(none) %v2, i64 %v3, ptr nofree readonly captures(none) %v4, i64 %v5, ptr nofree readonly captures(none) %v6, i64 %v7, i64 %v8, i64 %v9) #0 {
entry:
  %v24 = add i64 %v8, 1
  %v26.not = icmp ult i64 %v24, %v1
  br i1 %v26.not, label %bb1, label %bb9

bb1:                                              ; preds = %entry
  %v29 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v24
  %v30 = load i32, ptr %v29, align 4
  %v31 = zext i32 %v30 to i64
  %v32 = icmp ult i64 %v8, %v1
  br i1 %v32, label %bb3, label %bb10

bb3:                                              ; preds = %bb1
  %v34 = getelementptr inbounds [4 x i8], ptr %v0, i64 %v8
  %v35 = load i32, ptr %v34, align 4
  %v36 = zext i32 %v35 to i64
  %v37 = add i64 %v9, %v36
  %v40.not1 = icmp ult i64 %v37, %v31
  br i1 %v40.not1, label %bb5, label %bb9

bb5:                                              ; preds = %bb3, %bb5
  %v393 = phi i64 [ %v59, %bb5 ], [ %v37, %bb3 ]
  %v382 = phi float [ %0, %bb5 ], [ 0.000000e+00, %bb3 ]
  %v45 = getelementptr inbounds [4 x i8], ptr %v4, i64 %v393
  %v46 = load float, ptr %v45, align 4
  %v50 = getelementptr inbounds [4 x i8], ptr %v2, i64 %v393
  %v51 = load i32, ptr %v50, align 4
  %v52 = zext i32 %v51 to i64
  %v56 = getelementptr inbounds nuw [4 x i8], ptr %v6, i64 %v52
  %v57 = load float, ptr %v56, align 4
  %0 = tail call float @llvm.fma.f32(float %v46, float %v57, float %v382)
  %v59 = add nuw nsw i64 %v393, 32
  %v40.not = icmp samesign ult i64 %v59, %v31
  br i1 %v40.not, label %bb5, label %bb9

bb9:                                              ; preds = %bb5, %bb3, %entry
  %v60 = phi float [ 0.000000e+00, %entry ], [ 0.000000e+00, %bb3 ], [ %0, %bb5 ]
  ret float %v60

bb10:                                             ; preds = %bb1
  tail call void @llvm.trap() #10
  unreachable
}

; Function Attrs: convergent nounwind
define double @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treedEB4_(double %v0) #1 {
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
define float @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels58cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_warp_treefEB4_(float %v0) #2 {
entry:
  %v4.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v0, i32 16, i32 31) #10
  %v4.i5 = fadd contract float %v0, %v4.i
  %v4.i1 = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i5, i32 8, i32 31) #10
  %v4.i6 = fadd contract float %v4.i5, %v4.i1
  %v4.i2 = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i6, i32 4, i32 31) #10
  %v4.i7 = fadd contract float %v4.i6, %v4.i2
  %v4.i3 = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i7, i32 2, i32 31) #10
  %v4.i8 = fadd contract float %v4.i7, %v4.i3
  %v4.i4 = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i8, i32 1, i32 31) #10
  %v4.i9 = fadd contract float %v4.i8, %v4.i4
  ret float %v4.i9
}

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @copy_TID_6bc8b1ae90f394206fd5d246d8f6f54f(ptr noalias nofree nonnull readonly align 8 captures(none) %v0, i64 %v1, ptr nofree writeonly captures(address_is_null) %v2, i64 %v3) #3 {
entry:
  %v2.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #10
  %v3.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #10
  %v4.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #10
  %v9.i.i = zext nneg i32 %v2.i.i to i64
  %v10.i.i = zext nneg i32 %v3.i.i to i64
  %v17.i.i = mul nuw nsw i64 %v9.i.i, %v10.i.i
  %v11.i.i = zext nneg i32 %v4.i.i to i64
  %v18.i.i = add nuw nsw i64 %v17.i.i, %v11.i.i
  %v4.i3.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #10
  %v6.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #10
  %v5.i.i = icmp eq i32 %v4.i3.i, 1
  %v7.i.i = icmp eq i32 %v6.i.i, 1
  %v8.not.not.i.i = and i1 %v5.i.i, %v7.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #10
  %v14.i.i = icmp eq i32 %v13.i.i, 1
  %v15.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #10
  %v16.i.i = icmp eq i32 %v15.i.i, 1
  %v17.i4.i = and i1 %v14.i.i, %v16.i.i
  %.v18.i.i = and i1 %v8.not.not.i.i, %v17.i4.i
  %v22.i.i = select i1 %.v18.i.i, i64 %v18.i.i, i64 -1
  %v23.i = icmp ult i64 %v22.i.i, %v3
  %or.cond1.not.i = select i1 %.v18.i.i, i1 %v23.i, i1 false
  %v26.i = getelementptr inbounds [8 x i8], ptr %v2, i64 %v22.i.i
  %v372.i = icmp ne ptr %v2, null
  %v37.i = select i1 %or.cond1.not.i, i1 %v372.i, i1 false
  br i1 %v37.i, label %bb2.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsedJFCrbyRUL_4spmv.exit

bb2.i:                                            ; preds = %entry
  %v17.i = icmp ult i64 %v22.i.i, %v1
  br i1 %v17.i, label %bb4.i, label %bb15.i

bb4.i:                                            ; preds = %bb2.i
  %v19.i = getelementptr inbounds [8 x i8], ptr %v0, i64 %v22.i.i
  %v20.i = load double, ptr %v19.i, align 8
  store double %v20.i, ptr %v26.i, align 8
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsedJFCrbyRUL_4spmv.exit

bb15.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #10
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsedJFCrbyRUL_4spmv.exit: ; preds = %entry, %bb4.i
  ret void
}

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @copy_TID_f400e0671c254a85fea60f8f618b7ca9(ptr noalias nofree nonnull readonly align 4 captures(none) %v0, i64 %v1, ptr nofree writeonly captures(address_is_null) %v2, i64 %v3) #3 {
entry:
  %v2.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #10
  %v3.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #10
  %v4.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #10
  %v9.i.i = zext nneg i32 %v2.i.i to i64
  %v10.i.i = zext nneg i32 %v3.i.i to i64
  %v17.i.i = mul nuw nsw i64 %v9.i.i, %v10.i.i
  %v11.i.i = zext nneg i32 %v4.i.i to i64
  %v18.i.i = add nuw nsw i64 %v17.i.i, %v11.i.i
  %v4.i3.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #10
  %v6.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #10
  %v5.i.i = icmp eq i32 %v4.i3.i, 1
  %v7.i.i = icmp eq i32 %v6.i.i, 1
  %v8.not.not.i.i = and i1 %v5.i.i, %v7.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #10
  %v14.i.i = icmp eq i32 %v13.i.i, 1
  %v15.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #10
  %v16.i.i = icmp eq i32 %v15.i.i, 1
  %v17.i4.i = and i1 %v14.i.i, %v16.i.i
  %.v18.i.i = and i1 %v8.not.not.i.i, %v17.i4.i
  %v22.i.i = select i1 %.v18.i.i, i64 %v18.i.i, i64 -1
  %v23.i = icmp ult i64 %v22.i.i, %v3
  %or.cond1.not.i = select i1 %.v18.i.i, i1 %v23.i, i1 false
  %v26.i = getelementptr inbounds [4 x i8], ptr %v2, i64 %v22.i.i
  %v372.i = icmp ne ptr %v2, null
  %v37.i = select i1 %or.cond1.not.i, i1 %v372.i, i1 false
  br i1 %v37.i, label %bb2.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsedJFCrbyRUL_4spmv.exit

bb2.i:                                            ; preds = %entry
  %v17.i = icmp ult i64 %v22.i.i, %v1
  br i1 %v17.i, label %bb4.i, label %bb15.i

bb4.i:                                            ; preds = %bb2.i
  %v19.i = getelementptr inbounds [4 x i8], ptr %v0, i64 %v22.i.i
  %v20.i = load float, ptr %v19.i, align 4
  store float %v20.i, ptr %v26.i, align 4
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsedJFCrbyRUL_4spmv.exit

bb15.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #10
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsedJFCrbyRUL_4spmv.exit: ; preds = %entry, %bb4.i
  ret void
}

; Function Attrs: convergent nounwind
define ptx_kernel void @spmv_csr_TID_47d25e19e5df3ee8d78bfea55c199b3b(ptr noalias nofree nonnull readonly align 4 captures(none) %v0, i64 %v1, ptr noalias nofree nonnull readonly align 4 captures(none) %v2, i64 %v3, ptr noalias nofree nonnull readonly align 8 captures(none) %v4, i64 %v5, ptr noalias nofree nonnull readonly align 8 captures(none) %v6, i64 %v7, ptr nofree writeonly captures(none) %v8, i64 %v9) #1 {
entry:
  %v2.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #10
  %v3.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #10
  %v4.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #10
  %v9.i.i = zext nneg i32 %v2.i.i to i64
  %v10.i.i = zext nneg i32 %v3.i.i to i64
  %v17.i.i = mul nuw nsw i64 %v9.i.i, %v10.i.i
  %v11.i.i = zext nneg i32 %v4.i.i to i64
  %v18.i.i = add nuw nsw i64 %v17.i.i, %v11.i.i
  %v4.i1.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #10
  %v6.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #10
  %v5.i.i = icmp eq i32 %v4.i1.i, 1
  %v7.i.i = icmp eq i32 %v6.i.i, 1
  %v8.not.not.i.i = and i1 %v5.i.i, %v7.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #10
  %v14.i.i = icmp eq i32 %v13.i.i, 1
  %v15.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #10
  %v16.i.i = icmp eq i32 %v15.i.i, 1
  %v17.i2.i = and i1 %v14.i.i, %v16.i.i
  %.v18.i.i = and i1 %v8.not.not.i.i, %v17.i2.i
  %v22.i.i = select i1 %.v18.i.i, i64 %v18.i.i, i64 -1
  %v30.i = lshr i64 %v22.i.i, 5
  %v31.i = and i64 %v22.i.i, 31
  %v24.i = add nuw nsw i64 %v30.i, 1
  %v26.not.i = icmp ult i64 %v24.i, %v1
  br i1 %v26.not.i, label %bb1.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsedJFCrbyRUL_4spmv.exit

bb1.i:                                            ; preds = %entry
  %v29.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v24.i
  %v30.i1 = load i32, ptr %v29.i, align 4
  %v31.i2 = zext i32 %v30.i1 to i64
  %v34.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v30.i
  %v35.i = load i32, ptr %v34.i, align 4
  %v36.i = zext i32 %v35.i to i64
  %v37.i = add nuw nsw i64 %v31.i, %v36.i
  %v40.not4.i = icmp samesign ult i64 %v37.i, %v31.i2
  br i1 %v40.not4.i, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsedJFCrbyRUL_4spmv.exit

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
  br i1 %v40.not.i, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsedJFCrbyRUL_4spmv.exit

bb17.i:                                           ; preds = %bb5.i
  tail call void @llvm.trap() #10
  unreachable

bb18.i:                                           ; preds = %bb7.i
  tail call void @llvm.trap() #10
  unreachable

bb19.i:                                           ; preds = %bb9.i
  tail call void @llvm.trap() #10
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsedJFCrbyRUL_4spmv.exit: ; preds = %bb11.i, %entry, %bb1.i
  %v60.i = phi double [ 0.000000e+00, %entry ], [ 0.000000e+00, %bb1.i ], [ %0, %bb11.i ]
  %v4.i.i6 = bitcast double %v60.i to i64
  %v5.i.i7 = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i.i6, i32 16, i32 -1) #11
  %v6.i.i8 = bitcast i64 %v5.i.i7 to double
  %v4.i13.i = fadd contract double %v60.i, %v6.i.i8
  %v4.i1.i9 = bitcast double %v4.i13.i to i64
  %v5.i2.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i1.i9, i32 8, i32 -1) #11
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
  %v47.i = icmp ne i64 %v31.i, 0
  %v42.i = icmp uge i64 %v30.i, %v9
  %or.cond.i = select i1 %v47.i, i1 true, i1 %v42.i
  br i1 %or.cond.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrdECsedJFCrbyRUL_4spmv.exit, label %bb3.i

bb3.i:                                            ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsedJFCrbyRUL_4spmv.exit
  %v45.i = getelementptr inbounds nuw [8 x i8], ptr %v8, i64 %v30.i
  %v6.i12.i = bitcast i64 %v5.i11.i to double
  %v4.i17.i = fadd contract double %v4.i16.i, %v6.i12.i
  store double %v4.i17.i, ptr %v45.i, align 8
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrdECsedJFCrbyRUL_4spmv.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrdECsedJFCrbyRUL_4spmv.exit: ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb0_ECsedJFCrbyRUL_4spmv.exit, %bb3.i
  ret void
}

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: readwrite)
define ptx_kernel void @spmv_csr_TID_a6b7a18a547f7ab5cfbea819d389bdc0(ptr noalias nofree nonnull readonly align 4 captures(none) %v0, i64 %v1, ptr noalias nofree nonnull readonly align 4 captures(none) %v2, i64 %v3, ptr noalias nofree nonnull readonly align 4 captures(none) %v4, i64 %v5, ptr noalias nofree nonnull readonly align 4 captures(none) %v6, i64 %v7, ptr nofree writeonly captures(none) %v8, i64 %v9) #4 {
entry:
  %v2.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #10
  %v3.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #10
  %v4.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #10
  %v9.i.i = zext nneg i32 %v2.i.i to i64
  %v10.i.i = zext nneg i32 %v3.i.i to i64
  %v17.i.i = mul nuw nsw i64 %v9.i.i, %v10.i.i
  %v11.i.i = zext nneg i32 %v4.i.i to i64
  %v18.i.i = add nuw nsw i64 %v17.i.i, %v11.i.i
  %v4.i1.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #10
  %v6.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #10
  %v5.i.i = icmp eq i32 %v4.i1.i, 1
  %v7.i.i = icmp eq i32 %v6.i.i, 1
  %v8.not.not.i.i = and i1 %v5.i.i, %v7.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #10
  %v14.i.i = icmp eq i32 %v13.i.i, 1
  %v15.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #10
  %v16.i.i = icmp eq i32 %v15.i.i, 1
  %v17.i2.i = and i1 %v14.i.i, %v16.i.i
  %.v18.i.i = and i1 %v8.not.not.i.i, %v17.i2.i
  %v22.i.i = select i1 %.v18.i.i, i64 %v18.i.i, i64 -1
  %v30.i = lshr i64 %v22.i.i, 5
  %v31.i = and i64 %v22.i.i, 31
  %v24.i = add nuw nsw i64 %v30.i, 1
  %v26.not.i = icmp ult i64 %v24.i, %v1
  br i1 %v26.not.i, label %bb1.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsedJFCrbyRUL_4spmv.exit

bb1.i:                                            ; preds = %entry
  %v29.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v24.i
  %v30.i1 = load i32, ptr %v29.i, align 4
  %v31.i2 = zext i32 %v30.i1 to i64
  %v34.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v30.i
  %v35.i = load i32, ptr %v34.i, align 4
  %v36.i = zext i32 %v35.i to i64
  %v37.i = add nuw nsw i64 %v31.i, %v36.i
  %v40.not4.i = icmp samesign ult i64 %v37.i, %v31.i2
  br i1 %v40.not4.i, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsedJFCrbyRUL_4spmv.exit

bb5.i:                                            ; preds = %bb1.i, %bb11.i
  %v396.i = phi i64 [ %v59.i, %bb11.i ], [ %v37.i, %bb1.i ]
  %v385.i = phi float [ %0, %bb11.i ], [ 0.000000e+00, %bb1.i ]
  %v43.i = icmp ult i64 %v396.i, %v5
  br i1 %v43.i, label %bb7.i, label %bb17.i

bb7.i:                                            ; preds = %bb5.i
  %v45.i4 = getelementptr inbounds nuw [4 x i8], ptr %v4, i64 %v396.i
  %v46.i5 = load float, ptr %v45.i4, align 4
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
  %0 = tail call float @llvm.fma.f32(float %v46.i5, float %v57.i, float %v385.i)
  %v59.i = add nuw nsw i64 %v396.i, 32
  %v40.not.i = icmp samesign ult i64 %v59.i, %v31.i2
  br i1 %v40.not.i, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsedJFCrbyRUL_4spmv.exit

bb17.i:                                           ; preds = %bb5.i
  tail call void @llvm.trap() #10
  unreachable

bb18.i:                                           ; preds = %bb7.i
  tail call void @llvm.trap() #10
  unreachable

bb19.i:                                           ; preds = %bb9.i
  tail call void @llvm.trap() #10
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsedJFCrbyRUL_4spmv.exit: ; preds = %bb11.i, %entry, %bb1.i
  %v60.i = phi float [ 0.000000e+00, %entry ], [ 0.000000e+00, %bb1.i ], [ %0, %bb11.i ]
  %v4.i.i6 = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v60.i, i32 16, i32 31) #10
  %v4.i5.i = fadd contract float %v60.i, %v4.i.i6
  %v4.i1.i7 = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i5.i, i32 8, i32 31) #10
  %v4.i6.i = fadd contract float %v4.i5.i, %v4.i1.i7
  %v4.i2.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i6.i, i32 4, i32 31) #10
  %v4.i7.i = fadd contract float %v4.i6.i, %v4.i2.i
  %v4.i3.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i7.i, i32 2, i32 31) #10
  %v4.i8.i = fadd contract float %v4.i7.i, %v4.i3.i
  %v4.i4.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i8.i, i32 1, i32 31) #10
  %v47.i = icmp ne i64 %v31.i, 0
  %v42.i = icmp uge i64 %v30.i, %v9
  %or.cond.i = select i1 %v47.i, i1 true, i1 %v42.i
  br i1 %or.cond.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrfECsedJFCrbyRUL_4spmv.exit, label %bb3.i

bb3.i:                                            ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsedJFCrbyRUL_4spmv.exit
  %v45.i = getelementptr inbounds nuw [4 x i8], ptr %v8, i64 %v30.i
  %v4.i9.i = fadd contract float %v4.i8.i, %v4.i4.i
  store float %v4.i9.i, ptr %v45.i, align 4
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrfECsedJFCrbyRUL_4spmv.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels8spmv_csrfECsedJFCrbyRUL_4spmv.exit: ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb0_ECsedJFCrbyRUL_4spmv.exit, %bb3.i
  ret void
}

; Function Attrs: convergent nounwind
define ptx_kernel void @spmv_csr_unchecked_TID_0c3df21999b43ac8dc94b1b7dab3bbed(ptr noalias nofree nonnull readonly align 4 captures(none) %v0, i64 %v1, ptr noalias nofree nonnull readonly align 4 captures(none) %v2, i64 %v3, ptr noalias nofree nonnull readonly align 8 captures(none) %v4, i64 %v5, ptr noalias nofree nonnull readonly align 8 captures(none) %v6, i64 %v7, ptr nofree writeonly captures(none) %v8, i64 %v9) #1 {
entry:
  %v2.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #10
  %v3.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #10
  %v4.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #10
  %v9.i.i = zext nneg i32 %v2.i.i to i64
  %v10.i.i = zext nneg i32 %v3.i.i to i64
  %v17.i.i = mul nuw nsw i64 %v9.i.i, %v10.i.i
  %v11.i.i = zext nneg i32 %v4.i.i to i64
  %v18.i.i = add nuw nsw i64 %v17.i.i, %v11.i.i
  %v4.i1.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #10
  %v6.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #10
  %v5.i.i = icmp eq i32 %v4.i1.i, 1
  %v7.i.i = icmp eq i32 %v6.i.i, 1
  %v8.not.not.i.i = and i1 %v5.i.i, %v7.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #10
  %v14.i.i = icmp eq i32 %v13.i.i, 1
  %v15.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #10
  %v16.i.i = icmp eq i32 %v15.i.i, 1
  %v17.i2.i = and i1 %v14.i.i, %v16.i.i
  %.v18.i.i = and i1 %v8.not.not.i.i, %v17.i2.i
  %v22.i.i = select i1 %.v18.i.i, i64 %v18.i.i, i64 -1
  %v30.i = lshr i64 %v22.i.i, 5
  %v31.i = and i64 %v22.i.i, 31
  %v24.i = add nuw nsw i64 %v30.i, 1
  %v26.not.i = icmp ult i64 %v24.i, %v1
  br i1 %v26.not.i, label %bb1.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb1_ECsedJFCrbyRUL_4spmv.exit

bb1.i:                                            ; preds = %entry
  %v29.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v24.i
  %v30.i1 = load i32, ptr %v29.i, align 4
  %v31.i2 = zext i32 %v30.i1 to i64
  %v34.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v30.i
  %v35.i = load i32, ptr %v34.i, align 4
  %v36.i = zext i32 %v35.i to i64
  %v37.i = add nuw nsw i64 %v31.i, %v36.i
  %v40.not1.i = icmp samesign ult i64 %v37.i, %v31.i2
  br i1 %v40.not1.i, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb1_ECsedJFCrbyRUL_4spmv.exit

bb5.i:                                            ; preds = %bb1.i, %bb5.i
  %v393.i = phi i64 [ %v59.i, %bb5.i ], [ %v37.i, %bb1.i ]
  %v382.i = phi double [ %0, %bb5.i ], [ 0.000000e+00, %bb1.i ]
  %v45.i4 = getelementptr inbounds nuw [8 x i8], ptr %v4, i64 %v393.i
  %v46.i5 = load double, ptr %v45.i4, align 8
  %v50.i = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v393.i
  %v51.i = load i32, ptr %v50.i, align 4
  %v52.i = zext i32 %v51.i to i64
  %v56.i = getelementptr inbounds nuw [8 x i8], ptr %v6, i64 %v52.i
  %v57.i = load double, ptr %v56.i, align 8
  %0 = tail call double @llvm.fma.f64(double %v46.i5, double %v57.i, double %v382.i)
  %v59.i = add nuw nsw i64 %v393.i, 32
  %v40.not.i = icmp samesign ult i64 %v59.i, %v31.i2
  br i1 %v40.not.i, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb1_ECsedJFCrbyRUL_4spmv.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb1_ECsedJFCrbyRUL_4spmv.exit: ; preds = %bb5.i, %entry, %bb1.i
  %v60.i = phi double [ 0.000000e+00, %entry ], [ 0.000000e+00, %bb1.i ], [ %0, %bb5.i ]
  %v4.i.i6 = bitcast double %v60.i to i64
  %v5.i.i7 = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i.i6, i32 16, i32 -1) #11
  %v6.i.i8 = bitcast i64 %v5.i.i7 to double
  %v4.i13.i = fadd contract double %v60.i, %v6.i.i8
  %v4.i1.i9 = bitcast double %v4.i13.i to i64
  %v5.i2.i = tail call i64 asm sideeffect "{ .reg .b32 lo; .reg .b32 hi; mov.b64 {lo, hi}, $1; shfl.sync.bfly.b32 lo, lo, $2, 31, $3; shfl.sync.bfly.b32 hi, hi, $2, 31, $3; mov.b64 $0, {lo, hi}; }", "=l,l,r,r"(i64 %v4.i1.i9, i32 8, i32 -1) #11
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
  %v47.i = icmp ne i64 %v31.i, 0
  %v42.i = icmp uge i64 %v30.i, %v9
  %or.cond.i = select i1 %v47.i, i1 true, i1 %v42.i
  br i1 %or.cond.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18spmv_csr_uncheckeddECsedJFCrbyRUL_4spmv.exit, label %bb3.i

bb3.i:                                            ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb1_ECsedJFCrbyRUL_4spmv.exit
  %v45.i = getelementptr inbounds nuw [8 x i8], ptr %v8, i64 %v30.i
  %v6.i12.i = bitcast i64 %v5.i11.i to double
  %v4.i17.i = fadd contract double %v4.i16.i, %v6.i12.i
  store double %v4.i17.i, ptr %v45.i, align 8
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18spmv_csr_uncheckeddECsedJFCrbyRUL_4spmv.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18spmv_csr_uncheckeddECsedJFCrbyRUL_4spmv.exit: ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanedKb1_ECsedJFCrbyRUL_4spmv.exit, %bb3.i
  ret void
}

; Function Attrs: convergent norecurse nounwind memory(argmem: readwrite, inaccessiblemem: readwrite)
define ptx_kernel void @spmv_csr_unchecked_TID_62268a2daebddd00c8c838b6419d6afc(ptr noalias nofree nonnull readonly align 4 captures(none) %v0, i64 %v1, ptr noalias nofree nonnull readonly align 4 captures(none) %v2, i64 %v3, ptr noalias nofree nonnull readonly align 4 captures(none) %v4, i64 %v5, ptr noalias nofree nonnull readonly align 4 captures(none) %v6, i64 %v7, ptr nofree writeonly captures(none) %v8, i64 %v9) #5 {
entry:
  %v2.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #10
  %v3.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #10
  %v4.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #10
  %v9.i = zext nneg i32 %v2.i to i64
  %v10.i = zext nneg i32 %v3.i to i64
  %v17.i = mul nuw nsw i64 %v9.i, %v10.i
  %v11.i = zext nneg i32 %v4.i to i64
  %v18.i = add nuw nsw i64 %v17.i, %v11.i
  %v4.i1 = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #10
  %v6.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #10
  %v5.i = icmp eq i32 %v4.i1, 1
  %v7.i = icmp eq i32 %v6.i, 1
  %v8.not.not.i = and i1 %v5.i, %v7.i
  %v13.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #10
  %v14.i = icmp eq i32 %v13.i, 1
  %v15.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #10
  %v16.i = icmp eq i32 %v15.i, 1
  %v17.i2 = and i1 %v14.i, %v16.i
  %.v18.i = and i1 %v8.not.not.i, %v17.i2
  %v22.i = select i1 %.v18.i, i64 %v18.i, i64 -1
  %v30.i = lshr i64 %v22.i, 5
  %v31.i = and i64 %v22.i, 31
  %v24.i = add nuw nsw i64 %v30.i, 1
  %v26.not.i = icmp ult i64 %v24.i, %v1
  br i1 %v26.not.i, label %bb1.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb1_ECsedJFCrbyRUL_4spmv.exit

bb1.i:                                            ; preds = %entry
  %v29.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v24.i
  %v30.i3 = load i32, ptr %v29.i, align 4
  %v31.i4 = zext i32 %v30.i3 to i64
  %v34.i = getelementptr inbounds nuw [4 x i8], ptr %v0, i64 %v30.i
  %v35.i = load i32, ptr %v34.i, align 4
  %v36.i = zext i32 %v35.i to i64
  %v37.i = add nuw nsw i64 %v31.i, %v36.i
  %v40.not1.i = icmp samesign ult i64 %v37.i, %v31.i4
  br i1 %v40.not1.i, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb1_ECsedJFCrbyRUL_4spmv.exit

bb5.i:                                            ; preds = %bb1.i, %bb5.i
  %v393.i = phi i64 [ %v59.i, %bb5.i ], [ %v37.i, %bb1.i ]
  %v382.i = phi float [ %0, %bb5.i ], [ 0.000000e+00, %bb1.i ]
  %v45.i6 = getelementptr inbounds nuw [4 x i8], ptr %v4, i64 %v393.i
  %v46.i7 = load float, ptr %v45.i6, align 4
  %v50.i = getelementptr inbounds nuw [4 x i8], ptr %v2, i64 %v393.i
  %v51.i = load i32, ptr %v50.i, align 4
  %v52.i = zext i32 %v51.i to i64
  %v56.i = getelementptr inbounds nuw [4 x i8], ptr %v6, i64 %v52.i
  %v57.i = load float, ptr %v56.i, align 4
  %0 = tail call float @llvm.fma.f32(float %v46.i7, float %v57.i, float %v382.i)
  %v59.i = add nuw nsw i64 %v393.i, 32
  %v40.not.i = icmp samesign ult i64 %v59.i, %v31.i4
  br i1 %v40.not.i, label %bb5.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb1_ECsedJFCrbyRUL_4spmv.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb1_ECsedJFCrbyRUL_4spmv.exit: ; preds = %bb5.i, %entry, %bb1.i
  %v60.i = phi float [ 0.000000e+00, %entry ], [ 0.000000e+00, %bb1.i ], [ %0, %bb5.i ]
  %v4.i.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v60.i, i32 16, i32 31) #10
  %v4.i5.i = fadd contract float %v60.i, %v4.i.i
  %v4.i1.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i5.i, i32 8, i32 31) #10
  %v4.i6.i = fadd contract float %v4.i5.i, %v4.i1.i
  %v4.i2.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i6.i, i32 4, i32 31) #10
  %v4.i7.i = fadd contract float %v4.i6.i, %v4.i2.i
  %v4.i3.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i7.i, i32 2, i32 31) #10
  %v4.i8.i = fadd contract float %v4.i7.i, %v4.i3.i
  %v4.i4.i = tail call float @llvm.nvvm.shfl.sync.bfly.f32(i32 -1, float %v4.i8.i, i32 1, i32 31) #10
  %v47.i = icmp ne i64 %v31.i, 0
  %v42.i = icmp uge i64 %v30.i, %v9
  %or.cond.i = select i1 %v47.i, i1 true, i1 %v42.i
  br i1 %or.cond.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18spmv_csr_uncheckedfECsedJFCrbyRUL_4spmv.exit, label %bb3.i

bb3.i:                                            ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb1_ECsedJFCrbyRUL_4spmv.exit
  %v45.i = getelementptr inbounds nuw [4 x i8], ptr %v8, i64 %v30.i
  %v4.i9.i = fadd contract float %v4.i8.i, %v4.i4.i
  store float %v4.i9.i, ptr %v45.i, align 4
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18spmv_csr_uncheckedfECsedJFCrbyRUL_4spmv.exit

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels18spmv_csr_uncheckedfECsedJFCrbyRUL_4spmv.exit: ; preds = %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels57cuda_oxide_codegen_v1_cuda_oxide_device_246e25db_csr_lanefKb1_ECsedJFCrbyRUL_4spmv.exit, %bb3.i
  ret void
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 0, 2147483647) i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 1025) i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 0, 1024) i32 @llvm.nvvm.read.ptx.sreg.tid.x() #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 1025) i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 65536) i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 65) i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 65536) i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #6

; Function Attrs: cold noreturn nounwind memory(inaccessiblemem: write)
declare void @llvm.trap() #7

; Function Attrs: convergent nocallback nounwind memory(inaccessiblemem: readwrite)
declare float @llvm.nvvm.shfl.sync.bfly.f32(i32, float, i32, i32) #8

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fma.f32(float, float, float) #9

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fma.f64(double, double, double) #9

attributes #0 = { convergent nounwind memory(argmem: read, inaccessiblemem: write) "target-cpu"="sm_120a" }
attributes #1 = { convergent nounwind "target-cpu"="sm_120a" }
attributes #2 = { convergent norecurse nounwind memory(inaccessiblemem: readwrite) "target-cpu"="sm_120a" }
attributes #3 = { convergent nounwind memory(argmem: readwrite, inaccessiblemem: write) "target-cpu"="sm_120a" }
attributes #4 = { convergent nounwind memory(argmem: readwrite, inaccessiblemem: readwrite) "target-cpu"="sm_120a" }
attributes #5 = { convergent norecurse nounwind memory(argmem: readwrite, inaccessiblemem: readwrite) "target-cpu"="sm_120a" }
attributes #6 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) "target-cpu"="sm_120a" }
attributes #7 = { cold noreturn nounwind memory(inaccessiblemem: write) "target-cpu"="sm_120a" }
attributes #8 = { convergent nocallback nounwind memory(inaccessiblemem: readwrite) "target-cpu"="sm_120a" }
attributes #9 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #10 = { convergent }
attributes #11 = { convergent nounwind }

!llvm.ident = !{!0}
!nvvmir.version = !{!1}

!0 = !{!"clang version 3.8.0 (tags/RELEASE_380/final)"}
!1 = !{i32 2, i32 0}
