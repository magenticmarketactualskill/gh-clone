Feature: Clone Repository
  As a developer
  I want to clone repositories using archives
  So that I can quickly download repository snapshots

  Scenario: Initialize configuration
    When I run "gh-clone init"
    Then a configuration file should be created

  Scenario: Show configuration
    When I run "gh-clone config"
    Then the configuration should be displayed

  Scenario: Detect GitHub repository
    Given a GitHub repository URL "https://github.com/owner/repo"
    When I detect the repository type
    Then it should be detected as GitHub

  Scenario: Detect GitLab repository
    Given a GitLab repository URL "https://gitlab.com/owner/repo"
    When I detect the repository type
    Then it should be detected as GitLab

  Scenario: Detect Bitbucket repository
    Given a Bitbucket repository URL "https://bitbucket.org/owner/repo"
    When I detect the repository type
    Then it should be detected as Bitbucket
