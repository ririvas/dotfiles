# NVIM Configuration

Built with LazyVim.

## Plugins

### Treesitter

1. `npm install -g tree-sitter-cli` or through other means
1. install stylua

### Roslyn

We use `seblyng/roslyn.nvim` for the C# LSP. The Roslyn language server must be installed separately.

Install the global tool from Microsoft's Azure DevOps feed:

```bash
dotnet tool install --global roslyn-language-server \
  --prerelease \
  --source https://pkgs.dev.azure.com/azure-public/vside/_packaging/vs-impl/nuget/v3/index.json
```

Update it with:

```bash
dotnet tool update --global roslyn-language-server \
  --prerelease \
  --source https://pkgs.dev.azure.com/azure-public/vside/_packaging/vs-impl/nuget/v3/index.json
```

Ensure `~/.dotnet/tools` is on `PATH`. Razor and CSHTML support is provided by Roslyn co-hosting and does not require a separate RZLS installation.
