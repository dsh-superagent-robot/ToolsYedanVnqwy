# ToolsYedanVnqwy（PDF扫描）

基于固定 planM（函数式核心 / 命令式外壳）架构实现的原生 iOS 文档扫描应用。

## 构建

```bash
xcodegen generate
xcodebuild -project ToolsYedanVnqwy.xcodeproj -scheme ToolsYedanVnqwy \
  -configuration Debug -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  -derivedDataPath ./DerivedData build
```

- Bundle ID：`com.scan.convert.halo`
- 最低系统版本：iOS 16.0，仅 iPhone（`TARGETED_DEVICE_FAMILY = "1"`）
- Swift 6.0，开启严格并发检查
- StoreKit 测试配置：`ToolsYedanVnqwy.storekit`
- 真实设备签名需在 Xcode 中选择开发团队，并在开发者账号中开通 `iCloud.com.scan.convert.halo` 容器

## 主要能力

- 首次启动三页引导（扫描 / OCR / 引导订阅）
- 首页文档库：文件夹、标签、搜索、四种排序、多选、批量移动/分享/删除、PDF 预览
- 相机扫描（自动边缘检测与透视裁剪、单张/批量/证件/护照、自动拍摄、闪光/切换相机）
- 相册、文件、外部 URL 导入（PDF 自动转页）
- 编辑：裁剪与透视、旋转、滤镜与自动增强、橡皮擦、文字、水印、签名（手写/图片/文字/日期/复选框）、叠加层编辑
- OCR：Vision 本地识别、语言选择、复制/分享、转 Word（DOCX）/PDF
- 分页排版、页码、重排、拆分、合并、压缩、安全 PDF、PDF/图片导出与分享
- Ask AI：按 `API文档/其他/AI问答.md` 接入配置获取、AES 解密、SSE 流式问答、深度思考、历史与额度
- iCloud 文档备份入口（真实同步需 iCloud 账号与开发者容器）
- StoreKit 2 订阅、恢复购买、全屏订阅页与受限操作拦截续接

功能性移除与授权说明见 `功能调整清单.md`；构建与验证记录见 `Verification/` 与 `阶段四校验报告.md`。
