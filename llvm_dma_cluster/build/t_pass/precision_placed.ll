; ModuleID = '/home/sysop/dma-tz/llvm_dma_cluster/build/t_pass/precision.ll'
source_filename = "/home/sysop/dma-tz/llvm_dma_cluster/tests/pass/precision.c"
target datalayout = "e-m:e-p:32:32-Fi8-i64:64-v128:64:128-a:0:32-n32-S64"
target triple = "thumbv8m.main-none-unknown-eabi"

%struct.memT = type { [32 x i8], [32 x i8] }
%struct.ctx = type { ptr }

@bufP1 = internal global [8 x i8] zeroinitializer, section ".dma.t.taskA", align 1, !dbg !0
@bufP2 = internal global [8 x i8] zeroinitializer, section ".dma.t.taskA", align 1, !dbg !44
@gp = internal unnamed_addr global ptr null, align 4, !dbg !56
@bufB = internal global [32 x i8] zeroinitializer, section ".dma.t.taskB", align 1, !dbg !37
@bufA = internal global [32 x i8] zeroinitializer, section ".dma.t.taskA", align 1, !dbg !31
@bufShared = internal global [16 x i8] zeroinitializer, section ".dma.s.0", align 1, !dbg !39
@bufV = internal global [8 x i8] zeroinitializer, section ".dma.t.taskV", align 1, !dbg !66
@bufNo = internal global [8 x i8] zeroinitializer, align 1, !dbg !70
@bufV2 = internal global [8 x i8] zeroinitializer, section ".dma.t.taskV", align 1, !dbg !68
@bufTest = internal global [8 x i8] zeroinitializer, section ".dma.t.taskS", align 1, !dbg !49
@s_memT = internal global %struct.memT zeroinitializer, section ".dma.h.taskT", align 1, !dbg !72
@bufH = internal global [16 x i8] zeroinitializer, section ".dma.x.taskQ", align 1, !dbg !80
@bufQ = internal global [16 x i8] zeroinitializer, section ".dma.t.taskQ", align 1, !dbg !78
@.str = private unnamed_addr constant [2 x i8] c"A\00", align 1, !dbg !7
@bufAnn = internal global [24 x i8] zeroinitializer, section ".dma.t.taskB", align 1, !dbg !51
@s_ctxB = internal global %struct.ctx zeroinitializer, align 4, !dbg !82
@.str.1 = private unnamed_addr constant [2 x i8] c"B\00", align 1, !dbg !14
@.str.2 = private unnamed_addr constant [2 x i8] c"H\00", align 1, !dbg !16
@.str.3 = private unnamed_addr constant [2 x i8] c"S\00", align 1, !dbg !18
@.str.4 = private unnamed_addr constant [2 x i8] c"T\00", align 1, !dbg !20
@.str.5 = private unnamed_addr constant [2 x i8] c"V\00", align 1, !dbg !22
@.str.6 = private unnamed_addr constant [3 x i8] c"T2\00", align 1, !dbg !24
@.str.7 = private unnamed_addr constant [2 x i8] c"Q\00", align 1, !dbg !29
@.str.8 = private unnamed_addr constant [10 x i8] c"dma:taskB\00", section "llvm.metadata"
@.str.9 = private unnamed_addr constant [59 x i8] c"/home/sysop/dma-tz/llvm_dma_cluster/tests/pass/precision.c\00", section "llvm.metadata"
@llvm.global.annotations = appending global [1 x { ptr, ptr, ptr, i32, ptr }] [{ ptr, ptr, ptr, i32, ptr } { ptr @bufAnn, ptr @.str.8, ptr @.str.9, i32 9, ptr null }], section "llvm.metadata"

; Function Attrs: nofree noinline norecurse noreturn nosync nounwind memory(none)
define dso_local void @timerTask(ptr nocapture readnone %0) #0 !dbg !94 {
  tail call void @llvm.dbg.value(metadata ptr poison, metadata !96, metadata !DIExpression()), !dbg !97
  br label %2, !dbg !98

2:                                                ; preds = %2, %1
  br label %2, !dbg !99, !llvm.loop !102
}

; Function Attrs: mustprogress nofree noinline norecurse nosync nounwind willreturn memory(write, argmem: none, inaccessiblemem: none)
define dso_local void @setp(i32 noundef %0) local_unnamed_addr #1 !dbg !106 {
  tail call void @llvm.dbg.value(metadata i32 %0, metadata !111, metadata !DIExpression()), !dbg !112
  %2 = icmp eq i32 %0, 0, !dbg !113
  %3 = select i1 %2, ptr @bufP2, ptr @bufP1, !dbg !113
  store ptr %3, ptr @gp, align 4, !dbg !114, !tbaa !115
  ret void, !dbg !119
}

; Function Attrs: noinline nounwind
define dso_local void @attack() local_unnamed_addr #2 !dbg !120 {
  %1 = tail call i32 @SINK(ptr noundef null, ptr noundef nonnull @bufB, i32 noundef 4) #6, !dbg !123
  ret void, !dbg !124
}

declare !dbg !125 dso_local i32 @SINK(ptr noundef, ptr noundef, i32 noundef) local_unnamed_addr #3

; Function Attrs: noinline nounwind
define dso_local void @taskA(ptr nocapture readnone %0) #2 !dbg !128 {
  tail call void @llvm.dbg.value(metadata ptr poison, metadata !130, metadata !DIExpression()), !dbg !131
  tail call fastcc void @helper(ptr noundef nonnull @bufA), !dbg !132
  tail call fastcc void @helper(ptr noundef nonnull @bufShared), !dbg !133
  %2 = load ptr, ptr @gp, align 4, !dbg !134, !tbaa !115
  %3 = tail call i32 @SINK(ptr noundef null, ptr noundef %2, i32 noundef 4) #6, !dbg !135
  tail call void @attack(), !dbg !136
  ret void, !dbg !137
}

; Function Attrs: noinline nounwind
define internal fastcc void @helper(ptr noundef %0) unnamed_addr #2 !dbg !138 {
  tail call void @llvm.dbg.value(metadata ptr %0, metadata !140, metadata !DIExpression()), !dbg !141
  %2 = tail call i32 @SINK(ptr noundef null, ptr noundef %0, i32 noundef 4) #6, !dbg !142
  ret void, !dbg !143
}

; Function Attrs: noinline nounwind
define dso_local void @taskB(ptr nocapture noundef readonly %0) #2 !dbg !144 {
  tail call void @llvm.dbg.value(metadata ptr %0, metadata !146, metadata !DIExpression()), !dbg !149
  tail call void @llvm.dbg.value(metadata ptr %0, metadata !147, metadata !DIExpression()), !dbg !149
  tail call fastcc void @helper(ptr noundef nonnull @bufB), !dbg !150
  tail call fastcc void @helper(ptr noundef nonnull getelementptr inbounds ([16 x i8], ptr @bufShared, i32 0, i32 8)), !dbg !151
  %2 = load ptr, ptr %0, align 4, !dbg !152, !tbaa !153
  %3 = tail call i32 @SINK(ptr noundef null, ptr noundef %2, i32 noundef 4) #6, !dbg !155
  ret void, !dbg !156
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(i64 immarg, ptr nocapture) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(i64 immarg, ptr nocapture) #4

; Function Attrs: noinline nounwind
define dso_local void @taskH(ptr nocapture readnone %0) #2 !dbg !157 {
  tail call void @llvm.dbg.value(metadata ptr poison, metadata !159, metadata !DIExpression()), !dbg !160
  %2 = tail call ptr @pvPortMalloc(i32 noundef 8) #6, !dbg !161
  %3 = tail call i32 @SINK(ptr noundef null, ptr noundef %2, i32 noundef 8) #6, !dbg !162
  ret void, !dbg !163
}

declare !dbg !164 dso_local ptr @pvPortMalloc(i32 noundef) local_unnamed_addr #3

; Function Attrs: noinline nounwind
define dso_local void @taskV(ptr nocapture readnone %0) #2 !dbg !167 {
  tail call void @llvm.dbg.value(metadata ptr poison, metadata !169, metadata !DIExpression()), !dbg !179
  tail call void @llvm.dbg.value(metadata i32 0, metadata !170, metadata !DIExpression()), !dbg !180
  tail call void @llvm.dbg.value(metadata i32 ptrtoint (ptr @bufV to i32), metadata !172, metadata !DIExpression()), !dbg !180
  tail call void @llvm.dbg.value(metadata i32 4, metadata !173, metadata !DIExpression()), !dbg !180
  %2 = tail call i32 asm sideeffect "svc $3", "={r0},{r1},{r2},i,{r0},~{memory}"(i32 ptrtoint (ptr @bufV to i32), i32 4, i32 110, i32 0) #6, !dbg !181, !srcloc !182
  tail call void @llvm.dbg.value(metadata i32 %2, metadata !170, metadata !DIExpression()), !dbg !180
  tail call void @llvm.dbg.value(metadata i32 0, metadata !174, metadata !DIExpression()), !dbg !183
  tail call void @llvm.dbg.value(metadata i32 ptrtoint (ptr @bufNo to i32), metadata !176, metadata !DIExpression()), !dbg !183
  tail call void @llvm.dbg.value(metadata i32 4, metadata !177, metadata !DIExpression()), !dbg !183
  %3 = tail call i32 asm sideeffect "svc $3", "={r0},{r1},{r2},i,{r0},~{memory}"(i32 ptrtoint (ptr @bufNo to i32), i32 4, i32 111, i32 0) #6, !dbg !184, !srcloc !185
  tail call void @llvm.dbg.value(metadata i32 %3, metadata !174, metadata !DIExpression()), !dbg !183
  tail call void @llvm.dbg.value(metadata i32 ptrtoint (ptr @bufV2 to i32), metadata !178, metadata !DIExpression()), !dbg !179
  tail call void asm sideeffect "svc #110", "{r1},~{r0},~{memory}"(i32 ptrtoint (ptr @bufV2 to i32)) #6, !dbg !186, !srcloc !187
  ret void, !dbg !188
}

; Function Attrs: noinline nounwind
define dso_local void @taskS(ptr nocapture readnone %0) #2 !dbg !189 {
  %2 = alloca [4 x i8], align 1, !DIAssignID !196
  call void @llvm.dbg.assign(metadata i1 undef, metadata !192, metadata !DIExpression(), metadata !196, metadata ptr %2, metadata !DIExpression()), !dbg !197
  tail call void @llvm.dbg.value(metadata ptr poison, metadata !191, metadata !DIExpression()), !dbg !197
  call void @llvm.lifetime.start.p0(i64 4, ptr nonnull %2) #6, !dbg !198
  %3 = call i32 @SINK(ptr noundef null, ptr noundef nonnull %2, i32 noundef 4) #6, !dbg !199
  %4 = call i32 @SINK(ptr noundef null, ptr noundef nonnull @bufTest, i32 noundef 4) #6, !dbg !200
  call void @llvm.lifetime.end.p0(i64 4, ptr nonnull %2) #6, !dbg !201
  ret void, !dbg !201
}

; Function Attrs: noinline nounwind
define dso_local void @taskT(ptr noundef %0) #2 !dbg !202 {
  tail call void @llvm.dbg.value(metadata ptr %0, metadata !204, metadata !DIExpression()), !dbg !206
  %2 = ptrtoint ptr %0 to i32, !dbg !207
  %3 = and i32 %2, 7, !dbg !208
  tail call void @llvm.dbg.value(metadata i32 %3, metadata !205, metadata !DIExpression()), !dbg !206
  %4 = tail call i32 @SINK(ptr noundef null, ptr noundef nonnull getelementptr inbounds (%struct.memT, ptr @s_memT, i32 0, i32 1), i32 noundef 4) #6, !dbg !209
  %5 = getelementptr inbounds %struct.memT, ptr @s_memT, i32 0, i32 1, i32 %3, !dbg !210
  %6 = tail call i32 @SINK(ptr noundef null, ptr noundef nonnull %5, i32 noundef 4) #6, !dbg !211
  %7 = tail call i32 @SINK(ptr noundef null, ptr noundef nonnull @bufH, i32 noundef 4) #6, !dbg !212
  ret void, !dbg !213
}

; Function Attrs: noinline nounwind
define dso_local void @taskQ(ptr nocapture readnone %0) #2 !dbg !214 {
  tail call void @llvm.dbg.value(metadata ptr poison, metadata !216, metadata !DIExpression()), !dbg !217
  %2 = tail call i32 @SINK(ptr noundef null, ptr noundef nonnull @bufQ, i32 noundef 4) #6, !dbg !218
  %3 = tail call i32 @SINK(ptr noundef null, ptr noundef nonnull @bufH, i32 noundef 4) #6, !dbg !219
  ret void, !dbg !220
}

; Function Attrs: noinline nounwind
define dso_local void @init() local_unnamed_addr #2 !dbg !221 {
  %1 = tail call i32 @xTaskCreate(ptr noundef nonnull @taskA, ptr noundef nonnull @.str, i16 noundef zeroext 128, ptr noundef null, i32 noundef 1, ptr noundef null) #6, !dbg !222
  store ptr @bufAnn, ptr @s_ctxB, align 4, !dbg !223, !tbaa !153
  %2 = tail call i32 @xTaskCreate(ptr noundef nonnull @taskB, ptr noundef nonnull @.str.1, i16 noundef zeroext 128, ptr noundef nonnull @s_ctxB, i32 noundef 1, ptr noundef null) #6, !dbg !224
  %3 = tail call i32 @xTaskCreate(ptr noundef nonnull @taskH, ptr noundef nonnull @.str.2, i16 noundef zeroext 128, ptr noundef null, i32 noundef 1, ptr noundef null) #6, !dbg !225
  %4 = tail call i32 @xTaskCreate(ptr noundef nonnull @taskS, ptr noundef nonnull @.str.3, i16 noundef zeroext 128, ptr noundef null, i32 noundef 1, ptr noundef null) #6, !dbg !226
  %5 = tail call i32 @xTaskCreate(ptr noundef nonnull @timerTask, ptr noundef nonnull @.str.4, i16 noundef zeroext 128, ptr noundef null, i32 noundef 1, ptr noundef null) #6, !dbg !227
  %6 = tail call i32 @xTaskCreate(ptr noundef nonnull @taskV, ptr noundef nonnull @.str.5, i16 noundef zeroext 128, ptr noundef null, i32 noundef 1, ptr noundef null) #6, !dbg !228
  %7 = tail call i32 @xTaskCreate(ptr noundef nonnull @taskT, ptr noundef nonnull @.str.6, i16 noundef zeroext 128, ptr noundef null, i32 noundef 1, ptr noundef null) #6, !dbg !229
  %8 = tail call i32 @xTaskCreate(ptr noundef nonnull @taskQ, ptr noundef nonnull @.str.7, i16 noundef zeroext 128, ptr noundef null, i32 noundef 1, ptr noundef null) #6, !dbg !230
  ret void, !dbg !231
}

declare !dbg !232 dso_local i32 @xTaskCreate(ptr noundef, ptr noundef, i16 noundef zeroext, ptr noundef, i32 noundef, ptr noundef) local_unnamed_addr #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare void @llvm.dbg.assign(metadata, metadata, metadata, metadata, metadata, metadata) #5

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare void @llvm.dbg.value(metadata, metadata, metadata) #5

attributes #0 = { nofree noinline norecurse noreturn nosync nounwind memory(none) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="cortex-m33" "target-features"="+armv8-m.main,+dsp,+hwdiv,+soft-float,+strict-align,+thumb-mode,-aes,-bf16,-cdecp0,-cdecp1,-cdecp2,-cdecp3,-cdecp4,-cdecp5,-cdecp6,-cdecp7,-crc,-crypto,-d32,-dotprod,-fp-armv8,-fp-armv8d16,-fp-armv8d16sp,-fp-armv8sp,-fp16,-fp16fml,-fp64,-fpregs,-fullfp16,-hwdiv-arm,-i8mm,-lob,-mve,-mve.fp,-neon,-pacbti,-ras,-sb,-sha2,-vfp2,-vfp2sp,-vfp3,-vfp3d16,-vfp3d16sp,-vfp3sp,-vfp4,-vfp4d16,-vfp4d16sp,-vfp4sp" "use-soft-float"="true" }
attributes #1 = { mustprogress nofree noinline norecurse nosync nounwind willreturn memory(write, argmem: none, inaccessiblemem: none) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="cortex-m33" "target-features"="+armv8-m.main,+dsp,+hwdiv,+soft-float,+strict-align,+thumb-mode,-aes,-bf16,-cdecp0,-cdecp1,-cdecp2,-cdecp3,-cdecp4,-cdecp5,-cdecp6,-cdecp7,-crc,-crypto,-d32,-dotprod,-fp-armv8,-fp-armv8d16,-fp-armv8d16sp,-fp-armv8sp,-fp16,-fp16fml,-fp64,-fpregs,-fullfp16,-hwdiv-arm,-i8mm,-lob,-mve,-mve.fp,-neon,-pacbti,-ras,-sb,-sha2,-vfp2,-vfp2sp,-vfp3,-vfp3d16,-vfp3d16sp,-vfp3sp,-vfp4,-vfp4d16,-vfp4d16sp,-vfp4sp" "use-soft-float"="true" }
attributes #2 = { noinline nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="cortex-m33" "target-features"="+armv8-m.main,+dsp,+hwdiv,+soft-float,+strict-align,+thumb-mode,-aes,-bf16,-cdecp0,-cdecp1,-cdecp2,-cdecp3,-cdecp4,-cdecp5,-cdecp6,-cdecp7,-crc,-crypto,-d32,-dotprod,-fp-armv8,-fp-armv8d16,-fp-armv8d16sp,-fp-armv8sp,-fp16,-fp16fml,-fp64,-fpregs,-fullfp16,-hwdiv-arm,-i8mm,-lob,-mve,-mve.fp,-neon,-pacbti,-ras,-sb,-sha2,-vfp2,-vfp2sp,-vfp3,-vfp3d16,-vfp3d16sp,-vfp3sp,-vfp4,-vfp4d16,-vfp4d16sp,-vfp4sp" "use-soft-float"="true" }
attributes #3 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="cortex-m33" "target-features"="+armv8-m.main,+dsp,+hwdiv,+soft-float,+strict-align,+thumb-mode,-aes,-bf16,-cdecp0,-cdecp1,-cdecp2,-cdecp3,-cdecp4,-cdecp5,-cdecp6,-cdecp7,-crc,-crypto,-d32,-dotprod,-fp-armv8,-fp-armv8d16,-fp-armv8d16sp,-fp-armv8sp,-fp16,-fp16fml,-fp64,-fpregs,-fullfp16,-hwdiv-arm,-i8mm,-lob,-mve,-mve.fp,-neon,-pacbti,-ras,-sb,-sha2,-vfp2,-vfp2sp,-vfp3,-vfp3d16,-vfp3d16sp,-vfp3sp,-vfp4,-vfp4d16,-vfp4d16sp,-vfp4sp" "use-soft-float"="true" }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!87, !88, !89, !90, !91, !92}
!llvm.ident = !{!93}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "bufP1", scope: !2, file: !9, line: 8, type: !46, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "Debian clang version 18.1.8 (18+b1)", isOptimized: true, flags: "/home/sysop/opt/root18/usr/lib/llvm-18/bin/clang --target=arm-none-eabi -mcpu=cortex-m33 -mthumb -O1 -fno-inline -g -S -emit-llvm /home/sysop/dma-tz/llvm_dma_cluster/tests/pass/precision.c -o /home/sysop/dma-tz/llvm_dma_cluster/build/t_pass/precision.ll", runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "/home/sysop/dma-tz/llvm_dma_cluster/tests/pass/precision.c", directory: "/home/sysop/dma-tz/llvm_dma_cluster", checksumkind: CSK_MD5, checksum: "8185fb959b805c96c5476daa8df51a81")
!4 = !{!5}
!5 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!6 = !{!7, !14, !16, !18, !20, !22, !24, !29, !31, !37, !39, !0, !44, !49, !51, !56, !59, !66, !68, !70, !72, !78, !80, !82}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !9, line: 48, type: !10, isLocal: true, isDefinition: true)
!9 = !DIFile(filename: "tests/pass/precision.c", directory: "/home/sysop/dma-tz/llvm_dma_cluster", checksumkind: CSK_MD5, checksum: "8185fb959b805c96c5476daa8df51a81")
!10 = !DICompositeType(tag: DW_TAG_array_type, baseType: !11, size: 16, elements: !12)
!11 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_unsigned_char)
!12 = !{!13}
!13 = !DISubrange(count: 2)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(scope: null, file: !9, line: 50, type: !10, isLocal: true, isDefinition: true)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(scope: null, file: !9, line: 51, type: !10, isLocal: true, isDefinition: true)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(scope: null, file: !9, line: 52, type: !10, isLocal: true, isDefinition: true)
!20 = !DIGlobalVariableExpression(var: !21, expr: !DIExpression())
!21 = distinct !DIGlobalVariable(scope: null, file: !9, line: 53, type: !10, isLocal: true, isDefinition: true)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !9, line: 54, type: !10, isLocal: true, isDefinition: true)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !9, line: 55, type: !26, isLocal: true, isDefinition: true)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !11, size: 24, elements: !27)
!27 = !{!28}
!28 = !DISubrange(count: 3)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(scope: null, file: !9, line: 56, type: !10, isLocal: true, isDefinition: true)
!31 = !DIGlobalVariableExpression(var: !32, expr: !DIExpression())
!32 = distinct !DIGlobalVariable(name: "bufA", scope: !2, file: !9, line: 8, type: !33, isLocal: true, isDefinition: true)
!33 = !DICompositeType(tag: DW_TAG_array_type, baseType: !34, size: 256, elements: !35)
!34 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!35 = !{!36}
!36 = !DISubrange(count: 32)
!37 = !DIGlobalVariableExpression(var: !38, expr: !DIExpression())
!38 = distinct !DIGlobalVariable(name: "bufB", scope: !2, file: !9, line: 8, type: !33, isLocal: true, isDefinition: true)
!39 = !DIGlobalVariableExpression(var: !40, expr: !DIExpression())
!40 = distinct !DIGlobalVariable(name: "bufShared", scope: !2, file: !9, line: 8, type: !41, isLocal: true, isDefinition: true)
!41 = !DICompositeType(tag: DW_TAG_array_type, baseType: !34, size: 128, elements: !42)
!42 = !{!43}
!43 = !DISubrange(count: 16)
!44 = !DIGlobalVariableExpression(var: !45, expr: !DIExpression())
!45 = distinct !DIGlobalVariable(name: "bufP2", scope: !2, file: !9, line: 8, type: !46, isLocal: true, isDefinition: true)
!46 = !DICompositeType(tag: DW_TAG_array_type, baseType: !34, size: 64, elements: !47)
!47 = !{!48}
!48 = !DISubrange(count: 8)
!49 = !DIGlobalVariableExpression(var: !50, expr: !DIExpression())
!50 = distinct !DIGlobalVariable(name: "bufTest", scope: !2, file: !9, line: 8, type: !46, isLocal: true, isDefinition: true)
!51 = !DIGlobalVariableExpression(var: !52, expr: !DIExpression())
!52 = distinct !DIGlobalVariable(name: "bufAnn", scope: !2, file: !9, line: 9, type: !53, isLocal: true, isDefinition: true)
!53 = !DICompositeType(tag: DW_TAG_array_type, baseType: !34, size: 192, elements: !54)
!54 = !{!55}
!55 = !DISubrange(count: 24)
!56 = !DIGlobalVariableExpression(var: !57, expr: !DIExpression())
!57 = distinct !DIGlobalVariable(name: "gp", scope: !2, file: !9, line: 12, type: !58, isLocal: true, isDefinition: true)
!58 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !34, size: 32)
!59 = !DIGlobalVariableExpression(var: !60, expr: !DIExpression())
!60 = distinct !DIGlobalVariable(name: "s_cb", scope: !2, file: !9, line: 13, type: !61, isLocal: true, isDefinition: true)
!61 = !DIDerivedType(tag: DW_TAG_typedef, name: "TimerCb", file: !9, line: 3, baseType: !62)
!62 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !63, size: 32)
!63 = !DISubroutineType(types: !64)
!64 = !{null, !65}
!65 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 32)
!66 = !DIGlobalVariableExpression(var: !67, expr: !DIExpression())
!67 = distinct !DIGlobalVariable(name: "bufV", scope: !2, file: !9, line: 25, type: !46, isLocal: true, isDefinition: true)
!68 = !DIGlobalVariableExpression(var: !69, expr: !DIExpression())
!69 = distinct !DIGlobalVariable(name: "bufV2", scope: !2, file: !9, line: 25, type: !46, isLocal: true, isDefinition: true)
!70 = !DIGlobalVariableExpression(var: !71, expr: !DIExpression())
!71 = distinct !DIGlobalVariable(name: "bufNo", scope: !2, file: !9, line: 25, type: !46, isLocal: true, isDefinition: true)
!72 = !DIGlobalVariableExpression(var: !73, expr: !DIExpression())
!73 = distinct !DIGlobalVariable(name: "s_memT", scope: !2, file: !9, line: 40, type: !74, isLocal: true, isDefinition: true)
!74 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "memT", file: !9, line: 39, size: 512, elements: !75)
!75 = !{!76, !77}
!76 = !DIDerivedType(tag: DW_TAG_member, name: "g", scope: !74, file: !9, line: 39, baseType: !33, size: 256)
!77 = !DIDerivedType(tag: DW_TAG_member, name: "dst", scope: !74, file: !9, line: 39, baseType: !33, size: 256, offset: 256)
!78 = !DIGlobalVariableExpression(var: !79, expr: !DIExpression())
!79 = distinct !DIGlobalVariable(name: "bufQ", scope: !2, file: !9, line: 41, type: !41, isLocal: true, isDefinition: true)
!80 = !DIGlobalVariableExpression(var: !81, expr: !DIExpression())
!81 = distinct !DIGlobalVariable(name: "bufH", scope: !2, file: !9, line: 41, type: !41, isLocal: true, isDefinition: true)
!82 = !DIGlobalVariableExpression(var: !83, expr: !DIExpression())
!83 = distinct !DIGlobalVariable(name: "s_ctxB", scope: !2, file: !9, line: 11, type: !84, isLocal: true, isDefinition: true)
!84 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "ctx", file: !9, line: 10, size: 32, elements: !85)
!85 = !{!86}
!86 = !DIDerivedType(tag: DW_TAG_member, name: "dst", scope: !84, file: !9, line: 10, baseType: !58, size: 32)
!87 = !{i32 7, !"Dwarf Version", i32 5}
!88 = !{i32 2, !"Debug Info Version", i32 3}
!89 = !{i32 1, !"wchar_size", i32 4}
!90 = !{i32 1, !"min_enum_size", i32 4}
!91 = !{i32 7, !"frame-pointer", i32 2}
!92 = !{i32 7, !"debug-info-assignment-tracking", i1 true}
!93 = !{!"Debian clang version 18.1.8 (18+b1)"}
!94 = distinct !DISubprogram(name: "timerTask", scope: !9, file: !9, line: 16, type: !63, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !95)
!95 = !{!96}
!96 = !DILocalVariable(name: "p", arg: 1, scope: !94, file: !9, line: 16, type: !65)
!97 = !DILocation(line: 0, scope: !94)
!98 = !DILocation(line: 16, column: 27, scope: !94)
!99 = !DILocation(line: 16, column: 27, scope: !100)
!100 = distinct !DILexicalBlock(scope: !101, file: !9, line: 16, column: 27)
!101 = distinct !DILexicalBlock(scope: !94, file: !9, line: 16, column: 27)
!102 = distinct !{!102, !103, !104, !105}
!103 = !DILocation(line: 16, column: 27, scope: !101)
!104 = !DILocation(line: 16, column: 42, scope: !101)
!105 = !{!"llvm.loop.unroll.disable"}
!106 = distinct !DISubprogram(name: "setp", scope: !9, file: !9, line: 18, type: !107, scopeLine: 18, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !110)
!107 = !DISubroutineType(types: !108)
!108 = !{null, !109}
!109 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!110 = !{!111}
!111 = !DILocalVariable(name: "x", arg: 1, scope: !106, file: !9, line: 18, type: !109)
!112 = !DILocation(line: 0, scope: !106)
!113 = !DILocation(line: 18, column: 25, scope: !106)
!114 = !DILocation(line: 18, column: 23, scope: !106)
!115 = !{!116, !116, i64 0}
!116 = !{!"any pointer", !117, i64 0}
!117 = !{!"omnipotent char", !118, i64 0}
!118 = !{!"Simple C/C++ TBAA"}
!119 = !DILocation(line: 18, column: 44, scope: !106)
!120 = distinct !DISubprogram(name: "attack", scope: !9, file: !9, line: 19, type: !121, scopeLine: 19, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2)
!121 = !DISubroutineType(types: !122)
!122 = !{null}
!123 = !DILocation(line: 19, column: 21, scope: !120)
!124 = !DILocation(line: 19, column: 39, scope: !120)
!125 = !DISubprogram(name: "SINK", scope: !9, file: !9, line: 5, type: !126, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!126 = !DISubroutineType(types: !127)
!127 = !{!109, !65, !65, !5}
!128 = distinct !DISubprogram(name: "taskA", scope: !9, file: !9, line: 21, type: !63, scopeLine: 21, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !129)
!129 = !{!130}
!130 = !DILocalVariable(name: "p", arg: 1, scope: !128, file: !9, line: 21, type: !65)
!131 = !DILocation(line: 0, scope: !128)
!132 = !DILocation(line: 21, column: 32, scope: !128)
!133 = !DILocation(line: 21, column: 46, scope: !128)
!134 = !DILocation(line: 21, column: 73, scope: !128)
!135 = !DILocation(line: 21, column: 65, scope: !128)
!136 = !DILocation(line: 21, column: 81, scope: !128)
!137 = !DILocation(line: 21, column: 91, scope: !128)
!138 = distinct !DISubprogram(name: "helper", scope: !9, file: !9, line: 17, type: !63, scopeLine: 17, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !139)
!139 = !{!140}
!140 = !DILocalVariable(name: "d", arg: 1, scope: !138, file: !9, line: 17, type: !65)
!141 = !DILocation(line: 0, scope: !138)
!142 = !DILocation(line: 17, column: 31, scope: !138)
!143 = !DILocation(line: 17, column: 46, scope: !138)
!144 = distinct !DISubprogram(name: "taskB", scope: !9, file: !9, line: 22, type: !63, scopeLine: 22, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !145)
!145 = !{!146, !147}
!146 = !DILocalVariable(name: "p", arg: 1, scope: !144, file: !9, line: 22, type: !65)
!147 = !DILocalVariable(name: "c", scope: !144, file: !9, line: 22, type: !148)
!148 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !84, size: 32)
!149 = !DILocation(line: 0, scope: !144)
!150 = !DILocation(line: 22, column: 42, scope: !144)
!151 = !DILocation(line: 22, column: 56, scope: !144)
!152 = !DILocation(line: 22, column: 90, scope: !144)
!153 = !{!154, !116, i64 0}
!154 = !{!"ctx", !116, i64 0}
!155 = !DILocation(line: 22, column: 79, scope: !144)
!156 = !DILocation(line: 22, column: 99, scope: !144)
!157 = distinct !DISubprogram(name: "taskH", scope: !9, file: !9, line: 23, type: !63, scopeLine: 23, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !158)
!158 = !{!159}
!159 = !DILocalVariable(name: "p", arg: 1, scope: !157, file: !9, line: 23, type: !65)
!160 = !DILocation(line: 0, scope: !157)
!161 = !DILocation(line: 23, column: 40, scope: !157)
!162 = !DILocation(line: 23, column: 32, scope: !157)
!163 = !DILocation(line: 23, column: 61, scope: !157)
!164 = !DISubprogram(name: "pvPortMalloc", scope: !9, file: !9, line: 6, type: !165, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!165 = !DISubroutineType(types: !166)
!166 = !{!65, !5}
!167 = distinct !DISubprogram(name: "taskV", scope: !9, file: !9, line: 28, type: !63, scopeLine: 29, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !168)
!168 = !{!169, !170, !172, !173, !174, !176, !177, !178}
!169 = !DILocalVariable(name: "p", arg: 1, scope: !167, file: !9, line: 28, type: !65)
!170 = !DILocalVariable(name: "r0", scope: !171, file: !9, line: 31, type: !5)
!171 = distinct !DILexicalBlock(scope: !167, file: !9, line: 31, column: 5)
!172 = !DILocalVariable(name: "r1", scope: !171, file: !9, line: 31, type: !5)
!173 = !DILocalVariable(name: "r2", scope: !171, file: !9, line: 31, type: !5)
!174 = !DILocalVariable(name: "r0", scope: !175, file: !9, line: 32, type: !5)
!175 = distinct !DILexicalBlock(scope: !167, file: !9, line: 32, column: 5)
!176 = !DILocalVariable(name: "r1", scope: !175, file: !9, line: 32, type: !5)
!177 = !DILocalVariable(name: "r2", scope: !175, file: !9, line: 32, type: !5)
!178 = !DILocalVariable(name: "r1", scope: !167, file: !9, line: 33, type: !5)
!179 = !DILocation(line: 0, scope: !167)
!180 = !DILocation(line: 0, scope: !171)
!181 = !DILocation(line: 31, column: 5, scope: !171)
!182 = !{i64 2147499822}
!183 = !DILocation(line: 0, scope: !175)
!184 = !DILocation(line: 32, column: 5, scope: !175)
!185 = !{i64 2147500064}
!186 = !DILocation(line: 34, column: 5, scope: !167)
!187 = !{i64 2076}
!188 = !DILocation(line: 35, column: 1, scope: !167)
!189 = distinct !DISubprogram(name: "taskS", scope: !9, file: !9, line: 36, type: !63, scopeLine: 36, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !190)
!190 = !{!191, !192}
!191 = !DILocalVariable(name: "p", arg: 1, scope: !189, file: !9, line: 36, type: !65)
!192 = !DILocalVariable(name: "l", scope: !189, file: !9, line: 36, type: !193)
!193 = !DICompositeType(tag: DW_TAG_array_type, baseType: !34, size: 32, elements: !194)
!194 = !{!195}
!195 = !DISubrange(count: 4)
!196 = distinct !DIAssignID()
!197 = !DILocation(line: 0, scope: !189)
!198 = !DILocation(line: 36, column: 23, scope: !189)
!199 = !DILocation(line: 36, column: 52, scope: !189)
!200 = !DILocation(line: 36, column: 67, scope: !189)
!201 = !DILocation(line: 36, column: 88, scope: !189)
!202 = distinct !DISubprogram(name: "taskT", scope: !9, file: !9, line: 42, type: !63, scopeLine: 42, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !203)
!203 = !{!204, !205}
!204 = !DILocalVariable(name: "p", arg: 1, scope: !202, file: !9, line: 42, type: !65)
!205 = !DILocalVariable(name: "i", scope: !202, file: !9, line: 42, type: !5)
!206 = !DILocation(line: 0, scope: !202)
!207 = !DILocation(line: 42, column: 36, scope: !202)
!208 = !DILocation(line: 42, column: 48, scope: !202)
!209 = !DILocation(line: 42, column: 54, scope: !202)
!210 = !DILocation(line: 42, column: 87, scope: !202)
!211 = !DILocation(line: 42, column: 78, scope: !202)
!212 = !DILocation(line: 42, column: 106, scope: !202)
!213 = !DILocation(line: 42, column: 124, scope: !202)
!214 = distinct !DISubprogram(name: "taskQ", scope: !9, file: !9, line: 43, type: !63, scopeLine: 43, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !215)
!215 = !{!216}
!216 = !DILocalVariable(name: "p", arg: 1, scope: !214, file: !9, line: 43, type: !65)
!217 = !DILocation(line: 0, scope: !214)
!218 = !DILocation(line: 43, column: 32, scope: !214)
!219 = !DILocation(line: 43, column: 50, scope: !214)
!220 = !DILocation(line: 43, column: 68, scope: !214)
!221 = distinct !DISubprogram(name: "init", scope: !9, file: !9, line: 45, type: !121, scopeLine: 46, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2)
!222 = !DILocation(line: 48, column: 5, scope: !221)
!223 = !DILocation(line: 49, column: 16, scope: !221)
!224 = !DILocation(line: 50, column: 5, scope: !221)
!225 = !DILocation(line: 51, column: 5, scope: !221)
!226 = !DILocation(line: 52, column: 5, scope: !221)
!227 = !DILocation(line: 53, column: 5, scope: !221)
!228 = !DILocation(line: 54, column: 5, scope: !221)
!229 = !DILocation(line: 55, column: 5, scope: !221)
!230 = !DILocation(line: 56, column: 5, scope: !221)
!231 = !DILocation(line: 57, column: 1, scope: !221)
!232 = !DISubprogram(name: "xTaskCreate", scope: !9, file: !9, line: 4, type: !233, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!233 = !DISubroutineType(types: !234)
!234 = !{!109, !235, !236, !238, !65, !5, !239}
!235 = !DIDerivedType(tag: DW_TAG_typedef, name: "TaskFunction_t", file: !9, line: 2, baseType: !62)
!236 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !237, size: 32)
!237 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !11)
!238 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!239 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !65, size: 32)
