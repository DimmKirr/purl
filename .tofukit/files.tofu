# ========================================
# FILE RESOURCES - Implementation Details
# ========================================
# Technical implementation specifications for purl project files

# ========================================
# COBRA ROOT COMMAND WITH HTTP PING
# ========================================
resource "tofukit_file" "cmd_root" {
  name        = "cmd/root.go"
  description = "Cobra root command extended with HTTP ping functionality"

  instructions = [
    {
      prompt = <<-EOF
      Extend the Cobra root command to implement HTTP ping functionality.

      TECHNICAL REQUIREMENTS:
      This file extends ${module.stack_go_viper_cobra_pterm.files.cobra_root_cmd.link} with HTTP ping behavior.

      BASE STRUCTURE:
      - Start with the standard Cobra root command structure from ${module.stack_go_viper_cobra_pterm.files.cobra_root_cmd.link}
      - Include all standard initialization: config loading, logger setup, flags
      - Maintain the init() function with cobra.OnInitialize for config loading

      HTTP PING IMPLEMENTATION:
      - Add Args: cobra.ExactArgs(1) to require exactly one URL argument
      - Add RunE function to the rootCmd that:
        1. Validates the URL argument (args[0])
        2. Creates HTTP client with reasonable timeout (e.g., 10 seconds)
        3. Enters infinite loop:
           a. Make HTTP GET request to the URL
           b. Record timestamp (ISO 8601 format)
           c. Measure response time
           d. Print: timestamp, status code, response time (using pterm for colors)
           e. Sleep for 1 second
        4. Handle errors gracefully (log but continue)
        5. Support graceful shutdown on interrupt

      IMPORTS NEEDED:
      - Standard packages: fmt, net/http, os, time
      - Project packages: github.com/DimmKirr/purl/internal/config, github.com/DimmKirr/purl/internal/logger
      - External packages: github.com/spf13/cobra, github.com/pterm/pterm

      OUTPUT FORMATTING:
      - Success: Green timestamp, status code, response time
      - Error: Red error message with timestamp
      - Use pterm.Success or pterm.Error for colored output

      EXAMPLE IMPLEMENTATION PATTERN:
      ```go
      var rootCmd = &cobra.Command{
        Use:   "purl [url]",
        Short: "HTTP ping utility",
        Args:  cobra.ExactArgs(1),
        RunE: func(cmd *cobra.Command, args []string) error {
          url := args[0]
          client := &http.Client{Timeout: 10 * time.Second}

          for {
            start := time.Now()
            resp, err := client.Get(url)
            duration := time.Since(start)

            timestamp := time.Now().UTC().Format(time.RFC3339)

            if err != nil {
              pterm.Error.Printf("%s ERROR %v\\n", timestamp, err)
            } else {
              resp.Body.Close()
              pterm.Success.Printf("%s %d %dms\\n", timestamp, resp.StatusCode, duration.Milliseconds())
            }

            time.Sleep(1 * time.Second)
          }
        },
      }
      ```

      Note: Keep the Execute() function and init() function from the stack's base implementation.
      EOF

      constraints = [
        "Extend ${module.stack_go_viper_cobra_pterm.files.cobra_root_cmd.link}, don't replace it completely",
        "Must accept exactly 1 URL argument",
        "Use net/http.Client with timeout",
        "Use time.Sleep(1 * time.Second) for interval",
        "Format timestamp as ISO 8601 (RFC3339)",
        "Use pterm for colored output",
        "Handle HTTP errors gracefully",
        "Keep all standard flags and initialization from stack"
      ]
    }
  ]

  verifications = [
    {
      command = "grep -q 'package cmd' cmd/root.go"
    },
    {
      command = "grep -q 'net/http' cmd/root.go"
    },
    {
      command = "grep -q 'time.Sleep' cmd/root.go"
    },
    {
      command = "grep -q 'StatusCode' cmd/root.go"
    },
    {
      command = "grep -q 'cobra\\.ExactArgs' cmd/root.go"
    },
    {
      command = "grep -q 'func Execute()' cmd/root.go"
    }
  ]
}
