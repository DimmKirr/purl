# ========================================
# PROJECT FEATURES
# ========================================
# Features specific to the purl project

# ========================================
# STATUS COMMAND FEATURE
# ========================================
resource "tofukit_feature" "status_command" {
  name        = "status-command"
  description = "Status command showing application version"

  requirements = [
    {
      name = "Status command output"

      instructions = [
        {
          prompt = <<-EOF
          Implement a status command that displays the application version information.

          BUSINESS REQUIREMENTS:
          - Command: When the user runs `purl version` or checks application status
          - Output: Display the current application version and git commit information
          - Format: Use ${module.stack_go_viper_cobra_pterm.kits.framework.pterm.link} for visually formatted output
          - Integration: Use ${module.stack_go_viper_cobra_pterm.kits.framework.cobra.link} command structure

          IMPLEMENTATION APPROACH:
          - This functionality is already provided by ${module.stack_go_viper_cobra_pterm.features.version_command.link}
          - Use the standard version command pattern from the stack
          - The version information will be injected via ldflags during build
          EOF

          constraints = [
            "Use ${module.stack_go_viper_cobra_pterm.features.version_command.link} for implementation",
            "Display application version, not Go runtime version"
          ]
        }
      ]

      verifications = []
    }
  ]

  # Reference stack's version command feature
  # Note: This feature is more of a "requirement declaration" that the version command should exist
  # The actual implementation comes from the stack
  kits = []
}

# ========================================
# HTTP PING FEATURE
# ========================================
resource "tofukit_feature" "http_ping" {
  name        = "http-ping"
  description = "HTTP ping utility for monitoring URL availability"

  files = {
    "cmd/root.go" = tofukit_file.cmd_root
  }

  requirements = [
    {
      name = "HTTP ping command"

      instructions = [
        {
          prompt = <<-EOF
          Implement HTTP ping functionality as the primary command behavior.

          BUSINESS REQUIREMENTS:
          - Command Usage: `purl http://google.com` (URL is a positional argument)
          - Behavior: Issue HTTP GET requests in a loop to the provided URL
          - Interval: 1 request per second (default)
          - Output Format: For each request, print:
            * ISO 8601 timestamp (e.g., 2025-11-01T12:34:56Z)
            * HTTP status code (e.g., 200)
            * Response time in milliseconds (e.g., 45ms)
          - Error Handling: Handle errors gracefully and continue running
          - Exit: Run until user interrupts (Ctrl+C)

          EXPECTED OUTPUT EXAMPLE:
          2025-11-01T12:34:56Z 200 45ms
          2025-11-01T12:34:57Z 200 42ms
          2025-11-01T12:34:58Z 200 48ms

          TECHNICAL INTEGRATION:
          - Use ${module.stack_go_viper_cobra_pterm.kits.framework.cobra.link} for command structure
          - Use ${module.stack_go_viper_cobra_pterm.kits.framework.pterm.link} for colored output
          - Implementation location: ${tofukit_file.cmd_root.link}
          EOF

          constraints = [
            "URL must be a required positional argument",
            "Default interval is 1 second between requests",
            "Continue running on individual request failures",
            "Use proper HTTP client with timeouts",
            "Display timestamps in ISO 8601 format",
            "Show response time in milliseconds"
          ]
        }
      ]

      verifications = [
        {
          command = "test -f cmd/root.go && echo 'exists'"
          expect  = "exists"
        },
        {
          command = "grep -q 'net/http' cmd/root.go && echo 'found'"
          expect  = "found"
        },
        {
          command = "grep -q 'time.Sleep' cmd/root.go && echo 'found'"
          expect  = "found"
        },
        {
          command = "grep -q 'StatusCode' cmd/root.go && echo 'found'"
          expect  = "found"
        },
        {
          command = "go build -o ${local.project_name} && timeout 3s ./${local.project_name} https://google.com 2>&1 | grep -qE '[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z [0-9]{3} [0-9]+ms' && echo 'OK' || echo 'FAILED'"
          expect  = "OK"
        }
      ]
    }
  ]

  kits = [
    module.stack_go_viper_cobra_pterm.kits.framework.cobra,
    module.stack_go_viper_cobra_pterm.kits.framework.pterm
  ]

  verifications = []
}
