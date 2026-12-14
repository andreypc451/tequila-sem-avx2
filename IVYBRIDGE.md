# Tequila sem AVX2 (Ivy Bridge)

Versão não oficial do Tequila v0.2.0 (recompdev/tequila) com o patch sem AVX2 de
Elzu400/vodka-ivybridge (commit 2f162cd; tradutor do trabalho unlarp-ivybridge, de allydevs0).
Licença GPL-3.0, como o original.

Build: GitHub Actions > "Build sem AVX2", ou `scripts\build-no-avx2.ps1` no Windows.
Depois de extrair, rode `scripts\get-runtimes.ps1`.

Estado: passa em `cargo check --all-targets` (alvo windows-gnu, sem compilar o C++).
Ainda não foi compilado com MSVC, testado nem executado no jogo.
