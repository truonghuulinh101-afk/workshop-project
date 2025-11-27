# Workshop Project

This project contains scripts to clean and analyze movie data. Follow the instructions below to create a virtual environment and install dependencies.

## Quick start (Windows PowerShell)

1. Open PowerShell in the project directory.
2. Create a virtual environment and activate it:

```powershell
# Create virtual environment
python -m venv .venv

# Activate (PowerShell)
.\.venv\Scripts\Activate.ps1
```

> ⚠️ 如果在 PowerShell 中看到错误："执行此脚本已被系统管理员禁止", 可以临时允许脚本运行：
```powershell
# 只在当前 PowerShell 会话中允许脚本执行，不会更改系统全局策略
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

3. Upgrade pip and install dependencies:

```powershell
# Option A: Activate the venv (recommended for interactive work), then install:
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt

# Option B: Run pip through the venv python without activating (good for scripts/CI):
.\.venv\Scripts\python.exe -m pip install --upgrade pip
.\.venv\Scripts\python.exe -m pip install -r requirements.txt

# Option C: Use the provided helper script that installs using the venv python (no activation needed):
.\activate_and_install.ps1

# Option D: Open a new PowerShell window with the venv activated (useful if you want an interactive shell already activated):
.\open_activated_shell.ps1
```

> ⚠️ 如果你想把激活和安装放在一行一起执行，请用分号分隔命令（或在单独的语句里执行）：
```
.\.venv\Scripts\Activate.ps1; python -m pip install -r requirements.txt
```

4. Run the script:

```powershell
python data_cleaning.py
```

## Quick start (macOS / Linux)

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
python data_cleaning.py
```

## Troubleshooting

- 如果 `pip` 报错“无法识别为命令”，请使用 `python -m pip`：

```powershell
python -m pip install -r requirements.txt
```

- 检查虚拟环境是否正确激活（PowerShell）:

```powershell
# 激活后查看 VIRTUAL_ENV
echo $env:VIRTUAL_ENV
python -c "import sys; print(sys.executable); print(sys.prefix)"
```

- 如果虚拟环境中缺少 pip，可以运行：

```powershell
python -m ensurepip --upgrade
python -m pip install --upgrade pip
```

- 如果 `python` 命令不是你期望的解释器，尝试使用 `py -3` 来替代：
- 如果 `python` 命令不是你期望的解释器，尝试使用 `py -3` 来替代：

```powershell
py -3 -m venv .venv
py -3 -m pip install -r requirements.txt

### SSL / 证书相关错误
如果你在运行 pip 时看到类似错误：

```
SSLError(SSLCertVerificationError(1, '[SSL: CERTIFICATE_VERIFY_FAILED] certificate verify failed: unable to get local issuer certificate (_ssl.c:1010)'))
```

这通常说明你的机器无法验证 PyPI 的 SSL 证书，常见原因包括：
- 处于公司网络，网络中间人（MITM）或代理替换了证书；
- 本机/系统证书链不完整或 Python/OpenSSL 未找到系统 CA；
- 个人网络/防火墙阻断或篡改 HTTPS 请求。

排查与临时解决方法：

1. 检查是否能从 PowerShell 访问 PyPI：

```powershell
# 测试连通性并查看是否有证书错误
try { Invoke-RestMethod -Uri https://pypi.org/simple/pip/ -Method Get; Write-Host 'OK' } catch { Write-Error $_ }
```

2. 检查 Python 使用的默认证书路径（查看 SSL 配置）：

```powershell
python -c "import ssl; print(ssl.get_default_verify_paths())"
```

3. 如果你能确认是公司内部证书，请让 IT 提供 CA 证书文件（`ca.pem`），然后把它添加到 pip/requests 的证书验证链：

```powershell
# 临时：在当前 PowerShell 进程设置环境变量
$env:REQUESTS_CA_BUNDLE = 'C:\path\to\ca.pem'
$env:SSL_CERT_FILE = 'C:\path\to\ca.pem'
python -m pip install -r requirements.txt

# 永久（用户范围）示例
[System.Environment]::SetEnvironmentVariable('REQUESTS_CA_BUNDLE', 'C:\path\to\ca.pem', 'User')
[System.Environment]::SetEnvironmentVariable('SSL_CERT_FILE', 'C:\path\to\ca.pem', 'User')
```

4. 如果是代理或需要 `HTTP/HTTPS_PROXY` 环境变量，请设置代理：

```powershell
$env:HTTPS_PROXY = 'http://proxy.company.com:3128'
$env:HTTP_PROXY = 'http://proxy.company.com:3128'
python -m pip install -r requirements.txt
```

5. 作为临时不安全的方案（仅在你接受风险且信任网络时使用），你可以放宽证书验证：

```powershell
python -m pip install -r requirements.txt --trusted-host pypi.org --trusted-host files.pythonhosted.org
```

6. 我已提供 `pip.ini.template`（在仓库根目录），你可以复制并修改为 `%APPDATA%\pip\pip.ini` 来持久化 `trusted-host`、`cert` 或 `proxy` 设置。

如果你不确定你的网络环境是否涉及代理或内网证书，请运行 `.\diag_venv.ps1` 并把输出贴给我，我会帮助分析下一步如何配置。 
```

## Notes
- If `python` isn't available, you can try `py -3` or use a Python installer to add it to PATH.
- The `requirements.txt` lists the minimum dependencies for this project. Add other packages as needed.
