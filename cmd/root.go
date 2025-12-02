package cmd

import (
	"context"
	"fmt"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/DimmKirr/purl/internal/config"
	"github.com/DimmKirr/purl/internal/logger"
	"github.com/spf13/cobra"
)

var rootCmd = &cobra.Command{
	Use:   "purl",
	Short: "A CLI application built with Cobra, Viper, and pterm",
	Long: `purl - A multi-protocol ping utility.

This is an extensible CLI framework for pinging various endpoints using different protocols.`,
	Args: cobra.ExactArgs(1),
	RunE: func(cmd *cobra.Command, args []string) error {
		return httpPing(args[0])
	},
}

func Execute() {
	if err := rootCmd.Execute(); err != nil {
		logger.Error("Command execution failed", "error", err)
		os.Exit(1)
	}
}

func init() {
	rootCmd.PersistentFlags().String("config", "", "Config file path")
	rootCmd.PersistentFlags().String("log-level", "info", "Log level (debug, info, warn, error)")
	rootCmd.PersistentFlags().Bool("quiet", false, "Enable quiet mode (suppress non-error output)")

	cobra.OnInitialize(initConfig)
}

func initConfig() {
	configFile, _ := rootCmd.PersistentFlags().GetString("config")
	if err := config.LoadConfig(configFile); err != nil {
		logger.Error("Failed to load config", "error", err)
		os.Exit(1)
	}

	quiet, _ := rootCmd.PersistentFlags().GetBool("quiet")
	if quiet {
		logger.SetQuietMode(true)
	}
}

func httpPing(url string) error {
	client := &http.Client{
		Timeout: 10 * time.Second,
	}

	// Create a context that we can cancel on signal
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	// Setup signal handling
	sigChan := make(chan os.Signal, 1)
	signal.Notify(sigChan, syscall.SIGINT, syscall.SIGTERM)

	ticker := time.NewTicker(1 * time.Second)
	defer ticker.Stop()

	for {
		select {
		case <-sigChan:
			return nil
		case <-ctx.Done():
			return nil
		case <-ticker.C:
			start := time.Now()
			req, err := http.NewRequestWithContext(ctx, "GET", url, nil)
			if err != nil {
				fmt.Printf("%s ERROR %v\n", time.Now().UTC().Format(time.RFC3339), err)
				continue
			}

			resp, err := client.Do(req)
			elapsed := time.Since(start)

			if err != nil {
				fmt.Printf("%s ERROR %v\n", time.Now().UTC().Format(time.RFC3339), err)
				continue
			}

			resp.Body.Close()
			fmt.Printf("%s %d %dms\n", time.Now().UTC().Format(time.RFC3339), resp.StatusCode, elapsed.Milliseconds())
		}
	}
}
