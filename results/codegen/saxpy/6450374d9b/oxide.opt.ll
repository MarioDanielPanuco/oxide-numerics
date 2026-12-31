; ModuleID = 'saxpy.linked.ll'
source_filename = "llvm-link"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"

@llvm.used = appending global [4 x ptr] [ptr @axpy_TID_3fc06621bd6818d242ab6ebb348aa2e3, ptr @axpy_TID_f4f35e72a208196f784432629df34d58, ptr @copy_TID_6bc8b1ae90f394206fd5d246d8f6f54f, ptr @copy_TID_f400e0671c254a85fea60f8f618b7ca9], section "llvm.metadata"

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @axpy_TID_3fc06621bd6818d242ab6ebb348aa2e3(double %v0, ptr noalias nofree nonnull readonly align 8 captures(none) %v1, i64 %v2, ptr nofree captures(address_is_null) %v3, i64 %v4) #0 {
entry:
  %v2.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #4
  %v3.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #4
  %v4.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #4
  %v9.i.i = zext nneg i32 %v2.i.i to i64
  %v10.i.i = zext nneg i32 %v3.i.i to i64
  %v17.i.i = mul nuw nsw i64 %v9.i.i, %v10.i.i
  %v11.i.i = zext nneg i32 %v4.i.i to i64
  %v18.i.i = add nuw nsw i64 %v17.i.i, %v11.i.i
  %v4.i3.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #4
  %v6.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #4
  %v5.i.i = icmp eq i32 %v4.i3.i, 1
  %v7.i.i = icmp eq i32 %v6.i.i, 1
  %v8.not.not.i.i = and i1 %v5.i.i, %v7.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #4
  %v14.i.i = icmp eq i32 %v13.i.i, 1
  %v15.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #4
  %v16.i.i = icmp eq i32 %v15.i.i, 1
  %v17.i4.i = and i1 %v14.i.i, %v16.i.i
  %.v18.i.i = and i1 %v8.not.not.i.i, %v17.i4.i
  %v22.i.i = select i1 %.v18.i.i, i64 %v18.i.i, i64 -1
  %v27.i = icmp ult i64 %v22.i.i, %v4
  %or.cond1.not.i = select i1 %.v18.i.i, i1 %v27.i, i1 false
  %v30.i = getelementptr inbounds [8 x i8], ptr %v3, i64 %v22.i.i
  %v412.i = icmp ne ptr %v3, null
  %v41.i = select i1 %or.cond1.not.i, i1 %v412.i, i1 false
  br i1 %v41.i, label %bb2.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpydECsjEyR5pGTlTf_5saxpy.exit

bb2.i:                                            ; preds = %entry
  %v19.i = icmp ult i64 %v22.i.i, %v2
  br i1 %v19.i, label %bb4.i, label %bb16.i

bb4.i:                                            ; preds = %bb2.i
  %v21.i = getelementptr inbounds [8 x i8], ptr %v1, i64 %v22.i.i
  %v22.i = load double, ptr %v21.i, align 8
  %v23.i = load double, ptr %v30.i, align 8
  %0 = tail call double @llvm.fma.f64(double %v0, double %v22.i, double %v23.i)
  store double %0, ptr %v30.i, align 8
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpydECsjEyR5pGTlTf_5saxpy.exit

bb16.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #4
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpydECsjEyR5pGTlTf_5saxpy.exit: ; preds = %entry, %bb4.i
  ret void
}

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @axpy_TID_f4f35e72a208196f784432629df34d58(float %v0, ptr noalias nofree nonnull readonly align 4 captures(none) %v1, i64 %v2, ptr nofree captures(address_is_null) %v3, i64 %v4) #0 {
entry:
  %v2.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #4
  %v3.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #4
  %v4.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #4
  %v9.i.i = zext nneg i32 %v2.i.i to i64
  %v10.i.i = zext nneg i32 %v3.i.i to i64
  %v17.i.i = mul nuw nsw i64 %v9.i.i, %v10.i.i
  %v11.i.i = zext nneg i32 %v4.i.i to i64
  %v18.i.i = add nuw nsw i64 %v17.i.i, %v11.i.i
  %v4.i3.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #4
  %v6.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #4
  %v5.i.i = icmp eq i32 %v4.i3.i, 1
  %v7.i.i = icmp eq i32 %v6.i.i, 1
  %v8.not.not.i.i = and i1 %v5.i.i, %v7.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #4
  %v14.i.i = icmp eq i32 %v13.i.i, 1
  %v15.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #4
  %v16.i.i = icmp eq i32 %v15.i.i, 1
  %v17.i4.i = and i1 %v14.i.i, %v16.i.i
  %.v18.i.i = and i1 %v8.not.not.i.i, %v17.i4.i
  %v22.i.i = select i1 %.v18.i.i, i64 %v18.i.i, i64 -1
  %v27.i = icmp ult i64 %v22.i.i, %v4
  %or.cond1.not.i = select i1 %.v18.i.i, i1 %v27.i, i1 false
  %v30.i = getelementptr inbounds [4 x i8], ptr %v3, i64 %v22.i.i
  %v412.i = icmp ne ptr %v3, null
  %v41.i = select i1 %or.cond1.not.i, i1 %v412.i, i1 false
  br i1 %v41.i, label %bb2.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpyfECsjEyR5pGTlTf_5saxpy.exit

bb2.i:                                            ; preds = %entry
  %v19.i = icmp ult i64 %v22.i.i, %v2
  br i1 %v19.i, label %bb4.i, label %bb16.i

bb4.i:                                            ; preds = %bb2.i
  %v21.i = getelementptr inbounds [4 x i8], ptr %v1, i64 %v22.i.i
  %v22.i = load float, ptr %v21.i, align 4
  %v23.i = load float, ptr %v30.i, align 4
  %0 = tail call float @llvm.fma.f32(float %v0, float %v22.i, float %v23.i)
  store float %0, ptr %v30.i, align 4
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpyfECsjEyR5pGTlTf_5saxpy.exit

bb16.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #4
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpyfECsjEyR5pGTlTf_5saxpy.exit: ; preds = %entry, %bb4.i
  ret void
}

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @copy_TID_6bc8b1ae90f394206fd5d246d8f6f54f(ptr noalias nofree nonnull readonly align 8 captures(none) %v0, i64 %v1, ptr nofree writeonly captures(address_is_null) %v2, i64 %v3) #0 {
entry:
  %v2.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #4
  %v3.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #4
  %v4.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #4
  %v9.i.i = zext nneg i32 %v2.i.i to i64
  %v10.i.i = zext nneg i32 %v3.i.i to i64
  %v17.i.i = mul nuw nsw i64 %v9.i.i, %v10.i.i
  %v11.i.i = zext nneg i32 %v4.i.i to i64
  %v18.i.i = add nuw nsw i64 %v17.i.i, %v11.i.i
  %v4.i3.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #4
  %v6.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #4
  %v5.i.i = icmp eq i32 %v4.i3.i, 1
  %v7.i.i = icmp eq i32 %v6.i.i, 1
  %v8.not.not.i.i = and i1 %v5.i.i, %v7.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #4
  %v14.i.i = icmp eq i32 %v13.i.i, 1
  %v15.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #4
  %v16.i.i = icmp eq i32 %v15.i.i, 1
  %v17.i4.i = and i1 %v14.i.i, %v16.i.i
  %.v18.i.i = and i1 %v8.not.not.i.i, %v17.i4.i
  %v22.i.i = select i1 %.v18.i.i, i64 %v18.i.i, i64 -1
  %v23.i = icmp ult i64 %v22.i.i, %v3
  %or.cond1.not.i = select i1 %.v18.i.i, i1 %v23.i, i1 false
  %v26.i = getelementptr inbounds [8 x i8], ptr %v2, i64 %v22.i.i
  %v372.i = icmp ne ptr %v2, null
  %v37.i = select i1 %or.cond1.not.i, i1 %v372.i, i1 false
  br i1 %v37.i, label %bb2.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsjEyR5pGTlTf_5saxpy.exit

bb2.i:                                            ; preds = %entry
  %v17.i = icmp ult i64 %v22.i.i, %v1
  br i1 %v17.i, label %bb4.i, label %bb15.i

bb4.i:                                            ; preds = %bb2.i
  %v19.i = getelementptr inbounds [8 x i8], ptr %v0, i64 %v22.i.i
  %v20.i = load double, ptr %v19.i, align 8
  store double %v20.i, ptr %v26.i, align 8
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsjEyR5pGTlTf_5saxpy.exit

bb15.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #4
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsjEyR5pGTlTf_5saxpy.exit: ; preds = %entry, %bb4.i
  ret void
}

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @copy_TID_f400e0671c254a85fea60f8f618b7ca9(ptr noalias nofree nonnull readonly align 4 captures(none) %v0, i64 %v1, ptr nofree writeonly captures(address_is_null) %v2, i64 %v3) #0 {
entry:
  %v2.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #4
  %v3.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #4
  %v4.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #4
  %v9.i = zext nneg i32 %v2.i to i64
  %v10.i = zext nneg i32 %v3.i to i64
  %v17.i1 = mul nuw nsw i64 %v9.i, %v10.i
  %v11.i = zext nneg i32 %v4.i to i64
  %v18.i = add nuw nsw i64 %v17.i1, %v11.i
  %v4.i3 = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #4
  %v6.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #4
  %v5.i = icmp eq i32 %v4.i3, 1
  %v7.i = icmp eq i32 %v6.i, 1
  %v8.not.not.i = and i1 %v5.i, %v7.i
  %v13.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #4
  %v14.i = icmp eq i32 %v13.i, 1
  %v15.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #4
  %v16.i = icmp eq i32 %v15.i, 1
  %v17.i4 = and i1 %v14.i, %v16.i
  %.v18.i = and i1 %v8.not.not.i, %v17.i4
  %v22.i = select i1 %.v18.i, i64 %v18.i, i64 -1
  %v23.i = icmp ult i64 %v22.i, %v3
  %or.cond1.not.i = select i1 %.v18.i, i1 %v23.i, i1 false
  %v26.i = getelementptr inbounds [4 x i8], ptr %v2, i64 %v22.i
  %v372.i = icmp ne ptr %v2, null
  %v37.i = select i1 %or.cond1.not.i, i1 %v372.i, i1 false
  br i1 %v37.i, label %bb2.i, label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsjEyR5pGTlTf_5saxpy.exit

bb2.i:                                            ; preds = %entry
  %v17.i = icmp ult i64 %v22.i, %v1
  br i1 %v17.i, label %bb4.i, label %bb15.i

bb4.i:                                            ; preds = %bb2.i
  %v19.i = getelementptr inbounds [4 x i8], ptr %v0, i64 %v22.i
  %v20.i = load float, ptr %v19.i, align 4
  store float %v20.i, ptr %v26.i, align 4
  br label %_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsjEyR5pGTlTf_5saxpy.exit

bb15.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #4
  unreachable

_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsjEyR5pGTlTf_5saxpy.exit: ; preds = %entry, %bb4.i
  ret void
}

; Function Attrs: cold noreturn nounwind memory(inaccessiblemem: write)
declare void @llvm.trap() #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 0, 2147483647) i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 1025) i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 0, 1024) i32 @llvm.nvvm.read.ptx.sreg.tid.x() #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 1025) i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 65536) i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 65) i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare noundef range(i32 1, 65536) i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fma.f32(float, float, float) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fma.f64(double, double, double) #3

attributes #0 = { convergent nounwind memory(argmem: readwrite, inaccessiblemem: write) "target-cpu"="sm_120a" }
attributes #1 = { cold noreturn nounwind memory(inaccessiblemem: write) "target-cpu"="sm_120a" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) "target-cpu"="sm_120a" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { convergent }

!llvm.ident = !{!0}
!nvvmir.version = !{!1}

!0 = !{!"clang version 3.8.0 (tags/RELEASE_380/final)"}
!1 = !{i32 2, i32 0}
