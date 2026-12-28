# 鲸鱼打码器（独立版）

给图片自动识别并打码的纯前端工具：马赛克 / 高斯模糊 / 纯色遮挡，模型和 WASM 都在本地，图片不会上传到任何服务器。

## Windows：双击就能用

1. 解压整个文件夹
2. 双击 **启动.cmd**
3. 浏览器会自动打开 `http://127.0.0.1:8000/`

**不需要安装 Node.js 或 Python** —— 用的是 Windows 自带的 PowerShell。

那个黑窗口别关，关掉就停止服务了。

## Mac / Linux

需要 Node.js 或 Python3（二选一）：

```sh
sh 启动.sh
```

然后浏览器打开 `http://127.0.0.1:8000/`。

## 手机 / 平板

手机跑不了这些脚本。Windows 版只监听本机，其他设备访问不了。

如果要在手机上用，可以在电脑上跑 [nai-taglib](https://github.com/bygwla/nai-taglib) 标签库服务，再从同一个 Wi-Fi 下打开
`http://电脑IP:7788/tools/mosaic/`。

## 常见问题

**双击后闪一下就没了**
说明端口 8000 被占用了。打开 cmd，cd 到这个文件夹，运行：

```
powershell -NoProfile -ExecutionPolicy Bypass -File serve.ps1 8010
```

然后浏览器开 `http://127.0.0.1:8010/`。

**为什么不能直接双击 index.html**
这个工具要加载一个 43MB 的 AI 模型（ONNX），浏览器在 `file://` 协议下会拒绝加载本地模型文件，必须通过 http 访问。启动脚本就是在本地起一个只读的静态服务。

## 文件说明

| 文件 | 作用 |
|---|---|
| `启动.cmd` | Windows 一键启动 |
| `serve.ps1` | PowerShell 静态服务（Windows 自带，零依赖） |
| `启动.sh` + `server.mjs` | Mac/Linux 用（需要 node） |
| `index.html` | 主界面 |
| `app.js` / `detector.js` / `styles.css` | 程序本体 |
| `model/model.onnx` | 打码模型（43MB，离线） |
| `ort/` | ONNX Runtime WASM 引擎（11MB） |
