# Stop script execution when a non-terminating error occurs
$ErrorActionPreference = "Stop"

# Enable the use of Go vendor/ directory
$Env:GOFLAGS = "-mod=vendor"

ECHO "-- Installing Golang"
hab pkg install --ignore-local -c stable-20261214 core/go27/1.27.5
If ($LastExitCode -ne 0) { Exit $LastExitCode }
$GoPkgPath = hab pkg path core/go27/1.27.5
If ($LastExitCode -ne 0) { Exit $LastExitCode }
$Env:PATH = "$GoPkgPath\bin;$Env:PATH"

ECHO "-- Building chef-analyze EXE"
go build -o bin\chef-analyze_windows.exe
If ($LastExitCode -ne 0) { Exit $LastExitCode }

ECHO "-- Running integration tests (github.com/chef/chef-analyze/integration)"
$Env:CHEF_ANALYZE_BIN = (Get-PSDrive Habitat).Root + "\src\bin\chef-analyze_windows.exe"
go test github.com/chef/chef-analyze/integration -v
If ($LastExitCode -ne 0) { Exit $LastExitCode }
