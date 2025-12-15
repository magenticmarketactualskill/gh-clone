# gh-clone Gem Design

## Overview
A Ruby gem that provides a CLI tool for cloning repositories using GitHub's archive feature (via `gh` CLI) and emulating the same for non-GitHub repositories.

## Architecture

### Components

1. **CLI Interface** (`bin/gh-clone`)
   - Entry point for the command-line tool
   - Parses arguments and options
   - Delegates to appropriate handlers

2. **Configuration Management** (`lib/gh_clone/config.rb`)
   - Reads from `.gh-clone` folder (local and global)
   - Supports YAML configuration files
   - Hierarchy: project-level > user-level > defaults

3. **GitHub Archive Handler** (`lib/gh_clone/github_handler.rb`)
   - Uses `gh` CLI to download repository archives
   - Command: `gh repo archive <owner/repo>`
   - Extracts to target directory

4. **Generic Archive Handler** (`lib/gh_clone/generic_handler.rb`)
   - Emulates archive functionality for non-GitHub repos
   - Downloads archive via HTTP/HTTPS
   - Supports: GitLab, Bitbucket, Gitea, or any git hosting with archive URLs

5. **Repository Detector** (`lib/gh_clone/detector.rb`)
   - Determines if URL is GitHub or other
   - Parses repository information (owner, repo, ref)

6. **Extractor** (`lib/gh_clone/extractor.rb`)
   - Handles tar.gz/zip extraction
   - Renames extracted folder to match repo name

## Configuration Structure

### `.gh-clone/config.yml`

```yaml
# Default branch/ref to use
default_ref: main

# Target directory for clones
target_dir: ~/projects

# Archive format preference
format: tar.gz  # or zip

# Non-GitHub repository mappings
repositories:
  gitlab:
    base_url: https://gitlab.com
    archive_template: "{base_url}/{owner}/{repo}/-/archive/{ref}/{repo}-{ref}.tar.gz"
  
  bitbucket:
    base_url: https://bitbucket.org
    archive_template: "{base_url}/{owner}/{repo}/get/{ref}.tar.gz"
  
  custom:
    my-gitea:
      base_url: https://git.example.com
      archive_template: "{base_url}/{owner}/{repo}/archive/{ref}.tar.gz"
```

## CLI Usage

```bash
# Clone from GitHub (uses gh CLI)
gh-clone https://github.com/owner/repo
gh-clone owner/repo
gh-clone owner/repo --ref v1.0.0

# Clone from GitLab (emulated)
gh-clone https://gitlab.com/owner/repo

# Clone from custom git hosting
gh-clone https://git.example.com/owner/repo --provider my-gitea

# Initialize configuration
gh-clone --init

# Show current configuration
gh-clone --config
```

## Dependencies

- Ruby 3.3.6
- `gh` CLI (for GitHub support)
- Standard library: `fileutils`, `yaml`, `tmpdir`, `uri`, `net/http`
- Gems: `thor` (CLI framework), `rubyzip` (zip extraction)

## Directory Structure

```
gh-clone/
├── bin/
│   └── gh-clone                    # Executable
├── lib/
│   ├── gh_clone.rb                 # Main module
│   ├── gh_clone/
│   │   ├── version.rb              # Version constant
│   │   ├── cli.rb                  # Thor CLI class
│   │   ├── config.rb               # Configuration management
│   │   ├── detector.rb             # Repository type detection
│   │   ├── github_handler.rb       # GitHub archive handler
│   │   ├── generic_handler.rb      # Generic archive handler
│   │   └── extractor.rb            # Archive extraction
├── spec/
│   ├── spec_helper.rb
│   └── gh_clone/
│       ├── config_spec.rb
│       ├── detector_spec.rb
│       ├── github_handler_spec.rb
│       ├── generic_handler_spec.rb
│       └── extractor_spec.rb
├── features/                        # Cucumber tests
│   ├── support/
│   │   └── env.rb
│   └── clone_repository.feature
├── .gh-clone/
│   └── config.yml.example          # Example configuration
├── gh-clone.gemspec
├── Gemfile
├── Rakefile
├── README.md
└── LICENSE
```

## Implementation Notes

1. **GitHub Detection**: Check if URL contains `github.com` or matches `owner/repo` pattern
2. **gh CLI Integration**: Use `gh repo archive` or shell out to `gh api` for archive download
3. **Error Handling**: Graceful fallback if `gh` not installed, clear error messages
4. **Archive Extraction**: Strip top-level directory from archive (common in git archives)
5. **Configuration Precedence**: `.gh-clone/config.yml` in current dir > `~/.gh-clone/config.yml` > defaults
