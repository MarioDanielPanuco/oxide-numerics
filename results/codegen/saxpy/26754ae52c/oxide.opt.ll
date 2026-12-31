; ModuleID = 'saxpy.linked.ll'
source_filename = "llvm-link"
target datalayout = "e-i64:64-i128:128-v16:16-v32:32-n16:32:64"
target triple = "nvptx64-nvidia-cuda"

@.str = private unnamed_addr constant [11 x i8] c"__CUDA_FTZ\00", align 1
@llvm.used = appending global [4 x ptr] [ptr @copy_TID_7278b3375052ecb9c51d38a567026e6e, ptr @copy_TID_b7c00d0900a19ab410613f22b66ef6fa, ptr @saxpy_TID_162e5f0e890183a0b58201504a2bba03, ptr @saxpy_TID_416bc9f97d535a9150bb5ca8f3df73b7], section "llvm.metadata"

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @copy_TID_7278b3375052ecb9c51d38a567026e6e(ptr nofree readonly captures(none) %v0, i64 %v1, ptr nofree writeonly captures(address_is_null) %v2, i64 %v3) #0 {
entry:
  %v2.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #6
  %v3.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #6
  %v4.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #6
  %v9.i.i = zext nneg i32 %v2.i.i to i64
  %v10.i.i = zext nneg i32 %v3.i.i to i64
  %v17.i.i = mul nuw nsw i64 %v9.i.i, %v10.i.i
  %v11.i.i = zext nneg i32 %v4.i.i to i64
  %v18.i.i = add nuw nsw i64 %v17.i.i, %v11.i.i
  %v4.i3.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #6
  %v6.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #6
  %v5.i.i = icmp eq i32 %v4.i3.i, 1
  %v7.i.i = icmp eq i32 %v6.i.i, 1
  %v8.not.not.i.i = and i1 %v5.i.i, %v7.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #6
  %v14.i.i = icmp eq i32 %v13.i.i, 1
  %v15.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #6
  %v16.i.i = icmp eq i32 %v15.i.i, 1
  %v17.i4.i = and i1 %v14.i.i, %v16.i.i
  %.v18.i.i = and i1 %v8.not.not.i.i, %v17.i4.i
  %v22.i.i = select i1 %.v18.i.i, i64 %v18.i.i, i64 -1
  %v23.i = icmp ult i64 %v22.i.i, %v3
  %or.cond1.not.i = select i1 %.v18.i.i, i1 %v23.i, i1 false
  %v26.i = getelementptr inbounds [4 x i8], ptr %v2, i64 %v22.i.i
  %v372.i = icmp ne ptr %v2, null
  %v37.i = select i1 %or.cond1.not.i, i1 %v372.i, i1 false
  br i1 %v37.i, label %bb2.i, label %_RINvNtCs7HxIzRbU4c6_5saxpy7kernels4copyfEB4_.exit

bb2.i:                                            ; preds = %entry
  %v17.i = icmp ult i64 %v22.i.i, %v1
  br i1 %v17.i, label %bb3.i, label %bb14.i

bb3.i:                                            ; preds = %bb2.i
  %v19.i = getelementptr inbounds [4 x i8], ptr %v0, i64 %v22.i.i
  %v20.i = load float, ptr %v19.i, align 4
  store float %v20.i, ptr %v26.i, align 4
  br label %_RINvNtCs7HxIzRbU4c6_5saxpy7kernels4copyfEB4_.exit

bb14.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #6
  unreachable

_RINvNtCs7HxIzRbU4c6_5saxpy7kernels4copyfEB4_.exit: ; preds = %entry, %bb3.i
  ret void
}

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @copy_TID_b7c00d0900a19ab410613f22b66ef6fa(ptr nofree readonly captures(none) %v0, i64 %v1, ptr nofree writeonly captures(address_is_null) %v2, i64 %v3) #0 {
entry:
  %v2.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #6
  %v3.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #6
  %v4.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #6
  %v9.i.i = zext nneg i32 %v2.i.i to i64
  %v10.i.i = zext nneg i32 %v3.i.i to i64
  %v17.i.i = mul nuw nsw i64 %v9.i.i, %v10.i.i
  %v11.i.i = zext nneg i32 %v4.i.i to i64
  %v18.i.i = add nuw nsw i64 %v17.i.i, %v11.i.i
  %v4.i3.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #6
  %v6.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #6
  %v5.i.i = icmp eq i32 %v4.i3.i, 1
  %v7.i.i = icmp eq i32 %v6.i.i, 1
  %v8.not.not.i.i = and i1 %v5.i.i, %v7.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #6
  %v14.i.i = icmp eq i32 %v13.i.i, 1
  %v15.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #6
  %v16.i.i = icmp eq i32 %v15.i.i, 1
  %v17.i4.i = and i1 %v14.i.i, %v16.i.i
  %.v18.i.i = and i1 %v8.not.not.i.i, %v17.i4.i
  %v22.i.i = select i1 %.v18.i.i, i64 %v18.i.i, i64 -1
  %v23.i = icmp ult i64 %v22.i.i, %v3
  %or.cond1.not.i = select i1 %.v18.i.i, i1 %v23.i, i1 false
  %v26.i = getelementptr inbounds [8 x i8], ptr %v2, i64 %v22.i.i
  %v372.i = icmp ne ptr %v2, null
  %v37.i = select i1 %or.cond1.not.i, i1 %v372.i, i1 false
  br i1 %v37.i, label %bb2.i, label %_RINvNtCs7HxIzRbU4c6_5saxpy7kernels4copydEB4_.exit

bb2.i:                                            ; preds = %entry
  %v17.i = icmp ult i64 %v22.i.i, %v1
  br i1 %v17.i, label %bb3.i, label %bb14.i

bb3.i:                                            ; preds = %bb2.i
  %v19.i = getelementptr inbounds [8 x i8], ptr %v0, i64 %v22.i.i
  %v20.i = load double, ptr %v19.i, align 8
  store double %v20.i, ptr %v26.i, align 8
  br label %_RINvNtCs7HxIzRbU4c6_5saxpy7kernels4copydEB4_.exit

bb14.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #6
  unreachable

_RINvNtCs7HxIzRbU4c6_5saxpy7kernels4copydEB4_.exit: ; preds = %entry, %bb3.i
  ret void
}

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @saxpy_TID_162e5f0e890183a0b58201504a2bba03(float %v0, ptr nofree readonly captures(none) %v1, i64 %v2, ptr nofree captures(address_is_null) %v3, i64 %v4) #0 {
entry:
  %v2.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #6
  %v3.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #6
  %v4.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #6
  %v9.i.i = zext nneg i32 %v2.i.i to i64
  %v10.i.i = zext nneg i32 %v3.i.i to i64
  %v17.i.i = mul nuw nsw i64 %v9.i.i, %v10.i.i
  %v11.i.i = zext nneg i32 %v4.i.i to i64
  %v18.i.i = add nuw nsw i64 %v17.i.i, %v11.i.i
  %v4.i3.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #6
  %v6.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #6
  %v5.i.i = icmp eq i32 %v4.i3.i, 1
  %v7.i.i = icmp eq i32 %v6.i.i, 1
  %v8.not.not.i.i = and i1 %v5.i.i, %v7.i.i
  %v13.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #6
  %v14.i.i = icmp eq i32 %v13.i.i, 1
  %v15.i.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #6
  %v16.i.i = icmp eq i32 %v15.i.i, 1
  %v17.i4.i = and i1 %v14.i.i, %v16.i.i
  %.v18.i.i = and i1 %v8.not.not.i.i, %v17.i4.i
  %v22.i.i = select i1 %.v18.i.i, i64 %v18.i.i, i64 -1
  %v27.i = icmp ult i64 %v22.i.i, %v4
  %or.cond1.not.i = select i1 %.v18.i.i, i1 %v27.i, i1 false
  %v30.i = getelementptr inbounds [4 x i8], ptr %v3, i64 %v22.i.i
  %v412.i = icmp ne ptr %v3, null
  %v41.i = select i1 %or.cond1.not.i, i1 %v412.i, i1 false
  br i1 %v41.i, label %bb2.i, label %_RINvNtCs7HxIzRbU4c6_5saxpy7kernels5saxpyfEB4_.exit

bb2.i:                                            ; preds = %entry
  %v19.i = icmp ult i64 %v22.i.i, %v2
  br i1 %v19.i, label %bb3.i, label %bb15.i

bb3.i:                                            ; preds = %bb2.i
  %v21.i = getelementptr inbounds [4 x i8], ptr %v1, i64 %v22.i.i
  %v22.i = load float, ptr %v21.i, align 4
  %v23.i = load float, ptr %v30.i, align 4
  %0 = tail call i32 @__nvvm_reflect(ptr nonnull @.str) #7
  %.not.i = icmp eq i32 %0, 0
  %1 = tail call float @llvm.nvvm.fma.rn.ftz.f(float %v0, float %v22.i, float %v23.i) #7
  %2 = tail call float @llvm.fma.f32(float %v0, float %v22.i, float %v23.i)
  %.0.i = select i1 %.not.i, float %2, float %1
  store float %.0.i, ptr %v30.i, align 4
  br label %_RINvNtCs7HxIzRbU4c6_5saxpy7kernels5saxpyfEB4_.exit

bb15.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #6
  unreachable

_RINvNtCs7HxIzRbU4c6_5saxpy7kernels5saxpyfEB4_.exit: ; preds = %entry, %bb3.i
  ret void
}

; Function Attrs: convergent nounwind memory(argmem: readwrite, inaccessiblemem: write)
define ptx_kernel void @saxpy_TID_416bc9f97d535a9150bb5ca8f3df73b7(double %v0, ptr nofree readonly captures(none) %v1, i64 %v2, ptr nofree captures(address_is_null) %v3, i64 %v4) #0 {
entry:
  %v2.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x() #6
  %v3.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.x() #6
  %v4.i = tail call i32 @llvm.nvvm.read.ptx.sreg.tid.x() #6
  %v9.i = zext nneg i32 %v2.i to i64
  %v10.i = zext nneg i32 %v3.i to i64
  %v17.i = mul nuw nsw i64 %v9.i, %v10.i
  %v11.i = zext nneg i32 %v4.i to i64
  %v18.i = add nuw nsw i64 %v17.i, %v11.i
  %v4.i2 = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.y() #6
  %v6.i3 = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.y() #6
  %v5.i = icmp eq i32 %v4.i2, 1
  %v7.i = icmp eq i32 %v6.i3, 1
  %v8.not.not.i = and i1 %v5.i, %v7.i
  %v13.i = tail call i32 @llvm.nvvm.read.ptx.sreg.ntid.z() #6
  %v14.i = icmp eq i32 %v13.i, 1
  %v15.i = tail call i32 @llvm.nvvm.read.ptx.sreg.nctaid.z() #6
  %v16.i = icmp eq i32 %v15.i, 1
  %v17.i4 = and i1 %v14.i, %v16.i
  %.v18.i = and i1 %v8.not.not.i, %v17.i4
  %v22.i1 = select i1 %.v18.i, i64 %v18.i, i64 -1
  %v27.i = icmp ult i64 %v22.i1, %v4
  %or.cond1.not.i = select i1 %.v18.i, i1 %v27.i, i1 false
  %v30.i = getelementptr inbounds [8 x i8], ptr %v3, i64 %v22.i1
  %v412.i = icmp ne ptr %v3, null
  %v41.i = select i1 %or.cond1.not.i, i1 %v412.i, i1 false
  br i1 %v41.i, label %bb2.i, label %_RINvNtCs7HxIzRbU4c6_5saxpy7kernels5saxpydEB4_.exit

bb2.i:                                            ; preds = %entry
  %v19.i = icmp ult i64 %v22.i1, %v2
  br i1 %v19.i, label %bb3.i, label %bb15.i

bb3.i:                                            ; preds = %bb2.i
  %v21.i = getelementptr inbounds [8 x i8], ptr %v1, i64 %v22.i1
  %v22.i = load double, ptr %v21.i, align 8
  %v23.i = load double, ptr %v30.i, align 8
  %0 = tail call double @llvm.fma.f64(double %v0, double %v22.i, double %v23.i)
  store double %0, ptr %v30.i, align 8
  br label %_RINvNtCs7HxIzRbU4c6_5saxpy7kernels5saxpydEB4_.exit

bb15.i:                                           ; preds = %bb2.i
  tail call void @llvm.trap() #6
  unreachable

_RINvNtCs7HxIzRbU4c6_5saxpy7kernels5saxpydEB4_.exit: ; preds = %entry, %bb3.i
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

; Function Attrs: nofree nosync nounwind memory(none)
declare noundef i32 @__nvvm_reflect(ptr noundef) local_unnamed_addr #3

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.nvvm.fma.rn.ftz.f(float, float, float) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fma.f32(float, float, float) #5

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fma.f64(double, double, double) #5

attributes #0 = { convergent nounwind memory(argmem: readwrite, inaccessiblemem: write) }
attributes #1 = { cold noreturn nounwind memory(inaccessiblemem: write) }
attributes #2 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nofree nosync nounwind memory(none) "disable-tail-calls"="false" "frame-pointer"="all" "less-precise-fpmad"="false" "no-infs-fp-math"="false" "no-nans-fp-math"="false" "stack-protector-buffer-size"="8" "unsafe-fp-math"="false" "use-soft-float"="false" }
attributes #4 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { convergent }
attributes #7 = { nounwind }

!llvm.ident = !{!0}
!nvvmir.version = !{!1}

!0 = !{!"clang version 3.8.0 (tags/RELEASE_380/final)"}
!1 = !{i32 2, i32 0}
