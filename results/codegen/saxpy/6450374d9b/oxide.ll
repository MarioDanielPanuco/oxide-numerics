; ModuleID = 'builtin.module'
source_filename = "saxpy"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"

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
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpyfECsjEyR5pGTlTf_5saxpy(float %v10, ptr %v13, i64 %v14, ptr %v15, i64 %v16, ptr %v5) #0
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
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsjEyR5pGTlTf_5saxpy(ptr %v11, i64 %v12, ptr %v13, i64 %v14, ptr %v4) #0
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
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpydECsjEyR5pGTlTf_5saxpy(double %v10, ptr %v13, i64 %v14, ptr %v15, i64 %v16, ptr %v5) #0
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
  call void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsjEyR5pGTlTf_5saxpy(ptr %v11, i64 %v12, ptr %v13, i64 %v14, ptr %v4) #0
  br label %bb1
bb1:
  ret void
}

declare void @llvm.trap()

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpyfECsjEyR5pGTlTf_5saxpy(float %v0, ptr %v1, i64 %v2, ptr %v3, i64 %v4, ptr %v5) alwaysinline #0 {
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
  %v14 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjEyR5pGTlTf_5saxpy(ptr %v13) #0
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

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copyfECsjEyR5pGTlTf_5saxpy(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4) alwaysinline #0 {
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
  %v12 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjEyR5pGTlTf_5saxpy(ptr %v11) #0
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

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4axpydECsjEyR5pGTlTf_5saxpy(double %v0, ptr %v1, i64 %v2, ptr %v3, i64 %v4, ptr %v5) alwaysinline #0 {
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
  %v14 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjEyR5pGTlTf_5saxpy(ptr %v13) #0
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

define void @_RINvNtCs5ZqoGn4vfb3_5oxnum7kernels4copydECsjEyR5pGTlTf_5saxpy(ptr %v0, i64 %v1, ptr %v2, i64 %v3, ptr %v4) alwaysinline #0 {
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
  %v12 = call i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjEyR5pGTlTf_5saxpy(ptr %v11) #0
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

define i64 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal8index_1dNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjEyR5pGTlTf_5saxpy(ptr %v0) alwaysinline #0 {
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
  %v20 = call i1 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal22one_dimensional_launchNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjEyR5pGTlTf_5saxpy(ptr %v1) #0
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

declare i32 @llvm.nvvm.read.ptx.sreg.ntid.y()
declare i32 @llvm.nvvm.read.ptx.sreg.nctaid.y()
declare i32 @llvm.nvvm.read.ptx.sreg.ntid.z()
declare i32 @llvm.nvvm.read.ptx.sreg.nctaid.z()

define i1 @_RINvNtNtCs1tM0sXvAtlX_11cuda_device6thread10___internal22one_dimensional_launchNtB2_13UnknownDomainNtB2_17NativeCoordinatesECsjEyR5pGTlTf_5saxpy(ptr %v0) alwaysinline #0 {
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


@llvm.used = appending global [4 x ptr] [ptr @axpy_TID_3fc06621bd6818d242ab6ebb348aa2e3, ptr @axpy_TID_f4f35e72a208196f784432629df34d58, ptr @copy_TID_6bc8b1ae90f394206fd5d246d8f6f54f, ptr @copy_TID_f400e0671c254a85fea60f8f618b7ca9], section "llvm.metadata"

attributes #0 = { convergent }
