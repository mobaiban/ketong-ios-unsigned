# 如何生成 iOS 安装包（IPA）

## 三条路径速览

| 路径 | 需要 Mac | 需要付费开发者账号 | 产物 | 有效期 |
|---|---|---|---|---|
| A. Mac 本地一键出包 | 需要 | 需要 | 签名 IPA（可上架/可分发） | 长期 |
| B. GitHub Actions 云构建 | 不需要 | 需要 | 签名 IPA（可上架/可分发） | 长期 |
| **C. 云编译未签名 IPA + 手机端全能签重签** | **不需要** | **不需要** | 未签名 IPA → 手机上重签安装 | **7 天** |

> 全能签/轻松签这类手机端工具是**重签名 + 本机安装**工具，不是编译器，不能把网页或 Xcode 工程变成 IPA；它需要一个已经编译好的 `.ipa` 作为原料。路径 C 就是专门给它提供原料的。

## 为什么 Windows 不能直接产出 IPA
iOS 的编译器、SDK、代码签名工具全部来自 Apple 且只在 macOS 上运行，Apple 不允许在 Windows 上生成可安装/可上架的签名 IPA。因此这里提供**两条已配置好的自动化出包链路**，任选其一即可得到 `科同村务_iOS_v1.0.0.ipa`。

## 路径 A：有 Mac（最快，约 5 分钟）
1. 把本文件夹复制到 Mac，安装 Xcode 15+，并在 Xcode → Settings → Accounts 登录 Apple 开发者账号
2. 在终端执行：
   ```bash
   cd 科同村务_iOS_Xcode工程
   chmod +x build_ipa.sh
   ./build_ipa.sh ABCDE12345 app-store
   ```
   其中 `ABCDE12345` 换成你的 **Team ID**（developer.apple.com → Membership 可查）
3. 产物在 `dist/科同村务_iOS_v1.0.0.ipa`

导出方式可换成：
- `app-store`：上架 App Store（用 Xcode / Transporter 上传 App Store Connect）
- `ad-hoc`：给已登记 UDID 的设备分发安装（Apple Configurator / 爱思助手 / Diawi）
- `development`：Xcode 直接装到连接的测试机

脚本已配置自动签名、`-allowProvisioningUpdates`、Release 归档、导出与完整性校验，无需手工改工程。

## 路径 B：没有 Mac（GitHub Actions 云端构建）
工作流文件已写好：`.github/workflows/ios-ipa.yml`，使用 GitHub 提供的 macOS 运行器编译签名，**在 Windows 上操作即可下载 IPA**。

1. 在 GitHub 新建空仓库，把**本文件夹内的全部内容**推送到仓库根目录（`.github/` 也要在根目录）
2. 在 App Store Connect → 用户和访问 → 密钥，生成 App Store Connect API 密钥，下载 `AuthKey_XXXXXX.p8`（只会下载一次）
3. 在 Windows PowerShell 里把 p8 转成 base64 文本：
   ```powershell
   [Convert]::ToBase64String([IO.File]::ReadAllBytes("AuthKey_XXXXXX.p8"))
   ```
4. 仓库 → Settings → Secrets and variables → Actions → New repository secret，添加 4 个：

   | Secret | 值 |
   |---|---|
   | `TEAM_ID` | Apple Developer Team ID |
   | `ASC_API_KEY_ID` | API 密钥 ID（p8 文件名里的 XXXXXX） |
   | `ASC_API_ISSUER_ID` | API Issuer ID |
   | `ASC_API_KEY_P8_BASE64` | 第 3 步得到的 base64 文本 |

5. 仓库 → Actions → 「构建 iOS 安装包 IPA」→ Run workflow，选择导出方式后运行
6. 构建完成后在 Actions 运行页底部 **Artifacts** 下载 `科同村务_iOS_v1.0.0_xxx` 压缩包，里面就是签名 IPA

> 免费 GitHub 账号每月有 macOS 运行器额度（按分钟计，macOS 计速率较高），一次构建约 5–10 分钟。macOS 运行器只有付费/开源项目才较宽裕，若额度不足可改用 Codemagic、Bitrise、Appcircle 等同类云打包服务，配置思路相同。

## 路径 C：用「全能签」在手机上签名安装（无 Mac、无账号）
工作流文件：`.github/workflows/ios-unsigned-ipa.yml`，**不需要任何 Apple 账号和 Secrets**。它用 macOS 云端运行器把 SwiftUI 工程编译成 arm64 应用，按标准 `Payload/*.app` 结构打包成未签名 IPA；编译不需要证书，只有安装才需要签名，这一步交给手机上的全能签完成。

### 一键完成步骤 1-3（推荐，Windows 上双击即可）
工程内附 `run-build-ipa.bat` + `一键完成IPA.js`，只需一个 GitHub Personal Access Token，脚本自动完成「创建私有仓库 → 推送全部工程文件（含 `.github/`）→ 触发工作流 → 轮询构建 → 下载 Artifacts → 把 IPA 放到上级目录（桌面/最终完成）」。

1. GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic) → Generate new token，勾选 `repo` 和 `workflow`，复制 `ghp_...`
2. 双击 `run-build-ipa.bat`，粘贴 token 回车
3. 跑完后 `../科同村务_iOS_v1.0.0_未签名.ipa` 就是全能签要的原料；若云编译报错，脚本会自动打印构建日志末尾，把日志发我即可按日志修工程

> Token 只在内存中使用、不写入任何文件，用完建议在 GitHub 撤销。等价命令：`set GITHUB_TOKEN=ghp_xxx` 后 `node 一键完成IPA.js`；`GITHUB_REPO` 可改仓库名（默认 `ketong-ios-unsigned`），`DRY_RUN=1` 可只列出待推送文件。

### 手动方式（不想用脚本时）
1. 把本文件夹内容推送到 GitHub 仓库根目录（含 `.github/`）
2. Actions → 「构建未签名 IPA（供手机端签名工具）」→ Run workflow
3. 从 Artifacts 下载 `科同村务_iOS_v1.0.0_未签名`，解压得到 `科同村务_iOS_v1.0.0_未签名.ipa`
4. 把 IPA 传到 iPhone，用全能签打开：导入你的 Apple ID 或 `.p12` 证书 + `.mobileprovision` → 重签名 → 安装
5. 桌面出现「科同村务」原生 App，含启动过场画面、原生登录页、全屏 WebView

**限制（务必知晓）**：
- 个人免费 Apple ID 证书**只有 7 天有效期**，到期需重新签名安装；无法长期给多位村干部批量使用
- 只能装在证书关联/已登记的设备上，**不能上架 App Store、不能公开分发**
- 全能签本身一般要求设备已装巨魔商店（TrollStore）或越狱/特定企业签环境，普通未改动的 iPhone 装不上全能签
- 个人证书可能被 Apple 吊销；若安装提示签名/描述文件错误，换一个 Apple ID 或重新生成描述文件
- 工程只用系统 SwiftUI/WebKit，无第三方动态库，重签时一般不会出现嵌套 Frameworks 签名问题

> 该工作流未在真机 Mac 上实测，需云端运行一次确认编译通过；编译日志若有报错可直接发我，我按日志修工程。

## 上架前还需
- Apple Developer Program 会员（¥688/年）
- App Store Connect 里创建 App（Bundle ID `com.ketong.village`，若与他人重复需改成自己的唯一标识，同时同步修改 `Info.plist`、`build_ipa.sh`、workflow 与 `ExportOptions`）
- 应用截图：`../上架截图/iPhone_6.7英寸/` 内已有 3 张 1290×2796 展示图（网页渲染的示意图；正式提交建议用 Xcode 模拟器截图替换）
- 隐私政策 URL：`https://ketong-village.app.workbuddy.host/privacy.html?sharecode=COOX75LXAY`

## 工程内容
`KetongVillage.xcodeproj` + SwiftUI 源码：启动过场（SplashView / LaunchScreen.storyboard）、原生登录页（LoginView，调用 `/api/login`）、WKWebView 主界面（MainWebView，注入登录态与分享码）、1024 图标、横竖屏支持。另有 `run-build-ipa.bat` / `一键完成IPA.js`（自动完成步骤 1-3）与两条 GitHub Actions 工作流。最低 iOS 15.0，仅访问网络，不申请敏感权限。
