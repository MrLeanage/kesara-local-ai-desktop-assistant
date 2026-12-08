# NVIDIA Nemotron 3 Ultra
Create a developer API key at https://build.nvidia.com/nvidia/nemotron-3-ultra-550b-a55b.
In PowerShell, set the key for the current session without displaying it:
    $env:NVIDIA_API_KEY = [System.Net.NetworkCredential]::new('', (Read-Host 'NVIDIA API key' -AsSecureString)).Password
    & ".\Start Kesara Flutter.cmd"
In Workspace, click the AI engine settings (chip icon) and explicitly agree to cloud transmission.
NVIDIA is not enabled automatically. Keys are inherited in process environment, never saved in model-settings.json. Local Ollama remains selectable and is configured as fallback for retryable provider outages when NVIDIA is selected. The local fallback must already have a working runtime and model. API quota and charges are account dependent; no guarantee of free access.
NVIDIA uses the existing validated JSON action protocol and action approvals. Cloud completion is nonstreaming. No measured quality or speed improvements are claimed. Run existing launcher tests; verify live requests with your own key. Automatic complexity routing and comparative benchmark execution remain pending.
