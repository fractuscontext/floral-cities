{
  description = "Floral Cities Hugo theme: dev shell, linters and GitHub Pages build";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      git-hooks,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      biomeConfig =
        pkgs:
        pkgs.writeText "biome.json" (
          builtins.toJSON {
            files.includes = [
              "**/assets/**/*.css"
              "**/assets/**/*.js"
              "!**/assets/css/main.css" # Hugo template, not plain CSS
            ];
            formatter.enabled = false;
            linter.rules = {
              complexity.noImportantStyles = "off";
              style.noDescendingSpecificity = "off";
            };
          }
        );
    in
    {
      # Root of the current git repo, resolved when the script runs
      lib.mkRootPath = pkgs: "$(${pkgs.git}/bin/git rev-parse --show-toplevel)";

      # Command that serves the site in contentDir
      lib.mkDevServer =
        pkgs: contentDir:
        ''${pkgs.hugo}/bin/hugo server -DF --noHTTPCache --disableFastRender -s "${contentDir}" --baseURL http://localhost/'';

      # Command that builds the site in contentDir into contentDir/output
      lib.mkGhPages =
        pkgs: contentDir: ''${pkgs.hugo}/bin/hugo -F --gc --minify -s "${contentDir}" -d output'';

      # Lint checks for the repo in src
      lib.mkChecks = pkgs: src: {
        pre-commit-check = git-hooks.lib.${pkgs.stdenv.hostPlatform.system}.run {
          inherit src;
          hooks = {
            nixfmt.enable = true;
            biome = {
              enable = true;
              name = "CSS and JavaScript lint (Biome)";
              entry = "${pkgs.biome}/bin/biome lint --error-on-warnings --config-path=${biomeConfig pkgs}";
              files = "^assets/.*\\.(css|js)$";
              pass_filenames = false;
            };
            reuse = {
              enable = true;
              name = "REUSE licence check";
              entry = "${pkgs.reuse}/bin/reuse lint";
              pass_filenames = false;
            };
            gotmplfmt = {
              enable = true;
              name = "Go template format (gotmplfmt)";
              entry = "${pkgs.gotmplfmt-hugo}/bin/gotmplfmt -w";
              files = "^layouts/.*\\.html$";
            };
          };
        };
      };

      formatter = forAllSystems (pkgs: pkgs.nixfmt);

      checks = forAllSystems (pkgs: self.lib.mkChecks pkgs ./.);

      devShells = forAllSystems (
        pkgs:
        let
          contentDir = "${self.lib.mkRootPath pkgs}/test-site";

          run-local-server = pkgs.writeShellScriptBin "run-local-server" ''
            exec ${self.lib.mkDevServer pkgs contentDir} "$@"
          '';

          # Used by .github/workflows/deploy-pages.yml; pass -b <baseURL>
          build-github-pages = pkgs.writeShellScriptBin "build-github-pages" ''
            exec ${self.lib.mkGhPages pkgs contentDir} "$@"
          '';

          pre-commit = self.checks.${pkgs.stdenv.hostPlatform.system}.pre-commit-check;
        in
        {
          default = pkgs.mkShellNoCC {
            packages = [
              pkgs.hugo
              pkgs.reuse
              pkgs.biome
              pkgs.gotmplfmt-hugo
              pkgs.nixfmt
              run-local-server
              build-github-pages
            ];
            shellHook = ''
              ${pre-commit.shellHook}
              # The test site loads the theme from this working tree
              themes="${contentDir}/themes"
              mkdir -p "$themes"
              ln -snf ../.. "$themes/floral-cities"
              echo "Floral Cities shell ready: run-local-server, build-github-pages"
            '';
          };
        }
      );
    };
}
