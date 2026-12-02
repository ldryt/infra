{ pkgs, ... }:
let
  mdformat = pkgs.mdformat.withPlugins (
    ps: with ps; [
      mdformat-gfm
      mdformat-frontmatter
    ]
  );
in
{
  imports = [
    ./minimal.nix
    ../c.nix
  ];

  programs.helix = {
    extraPackages = with pkgs; [
      # TeX
      texlab
      ltex-ls-plus
      evince

      # Rust
      rust-analyzer
      rustfmt
      clang-tools
      lldb

      # GO
      gopls
      gotools

      # Typescript
      vscode-langservers-extracted
      prettier
      typescript
      typescript-language-server

      # Bash
      bash-language-server

      # Python
      black
      pyright

      # Markdown
      marksman
      mdformat

      # HCL
      terraform-ls

      # Misc
      dockerfile-language-server
      fortls
      taplo
      yaml-language-server
      bash-language-server
      neocmakelsp
      mesonlsp
    ];
    languages = {
      language-server = {
        ltex-plus.command = "ltex-ls-plus";
        typescript-language-server = {
          command = "typescript-language-server";
          args = [ "--stdio" ];
          config.tsserver.path = "${pkgs.typescript}/bin/tsserver";
        };
        eslint = {
          command = "vscode-eslint-language-server";
          args = [ "--stdio" ];
          config = {
            format = false;
            packageManages = "npm";
            nodePath = "";
            workingDirectory.mode = "auto";
            onIgnoredFiles = "off";
            run = "onType";
            validate = "on";
            useESLintClass = false;
            experimental = { };
            codeAction = {
              disableRuleComment = {
                enable = true;
                location = "separateLine";
              };
              showDocumentation.enable = true;
            };
          };
        };
        texlab.config.texlab = {
          build = {
            onSave = true;
            forwardSearchAfter = true;
            executable = "latexmk";
            args = [
              "-interaction=nonstopmode"
              "-pdf"
              "-lualatex"
              "%f"
            ];
          };
          forwardSearch = {
            executable = "evince";
            args = [ "%p" ];
          };
          chktex = {
            onOpenAndSave = true;
            onEdit = true;
          };
        };
      };
      language = [
        {
          name = "latex";
          language-servers = [
            "texlab"
            "ltex-plus"
          ];
          auto-format = true;
          auto-pairs = {
            "(" = ")";
            "`" = "'";
            "{" = "}";
          };
        }
        {
          name = "rust";
          formatter.command = "rustfmt";
          auto-format = true;
        }
        {
          name = "go";
          formatter.command = "goimports";
          auto-format = true;
        }
        {
          name = "javascript";
          language-servers = [
            {
              name = "typescript-language-server";
              except-features = [ "format" ];
            }
            {
              name = "eslint";
              except-features = [ "format" ];
            }
          ];
          auto-format = true;
          formatter = {
            command = "prettier";
            args = [
              "--parser"
              "typescript"
            ];
          };
        }
        {
          name = "python";
          language-servers = [ "pyright" ];
          formatter = {
            command = "black";
            args = [
              "--quiet"
              "-"
            ];
          };
          auto-format = true;
        }
        {
          name = "markdown";
          language-servers = [ "marksman" ];
          formatter = {
            command = "${mdformat}/bin/mdformat";
            args = [
              "--wrap"
              "80"
              "-"
            ];
          };
          auto-format = false;
        }
      ];
    };
  };
}
