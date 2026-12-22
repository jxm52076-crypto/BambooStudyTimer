param([switch]$Test)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    $fx = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319"
    $argsList = @('/nologo','/utf8output','/optimize+','/codepage:65001',"/lib:$fx\WPF",'/reference:WindowsBase.dll,PresentationFramework.dll,PresentationCore.dll,System.Xaml.dll','/resource:Main.xaml,Main.xaml','/resource:assets\cloud-lake-mist.png,cloud-lake-mist.png','/resource:assets\cloud-pig.ico,cloud-pig.ico','/win32icon:assets\cloud-pig.ico')
    if ($Test) {
        & "$fx\csc.exe" @argsList /target:exe /main:Bamboo.Tests /out:tests\Test.exe App.cs Clock.cs Calendar.cs tests\Tests.cs
        if ($LASTEXITCODE) { throw "Test build failed" }
        & .\tests\Test.exe
        if ($LASTEXITCODE) { throw "Tests failed" }
    } else {
        & "$fx\csc.exe" @argsList /target:winexe "/out:Piggy Study Timer.exe" App.cs Clock.cs Calendar.cs
        if ($LASTEXITCODE) { throw "Build failed" }
    }
} finally { Pop-Location }
