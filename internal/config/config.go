package config

import (
	"os"
	"strings"

	"github.com/DimmKirr/purl/internal/logger"
	"github.com/spf13/viper"
)

type Config struct {
	LogLevel     string
	LogPlainText bool
}

func LoadConfig(configFile string) error {
	v := viper.New()

	// Set environment variable support
	v.SetEnvPrefix("PURL")
	v.AutomaticEnv()

	// Set default values
	v.SetDefault("log_level", "info")
	v.SetDefault("log_plain_text", false)

	// Load config file if specified
	if configFile != "" {
		v.SetConfigFile(configFile)
		if err := v.ReadInConfig(); err != nil {
			// Only return error if the file doesn't exist but was explicitly specified
			if !isConfigFileNotFoundError(err) {
				return err
			}
		}
	} else {
		// Search for config file in default locations
		v.SetConfigName("purl")
		v.SetConfigType("yaml")
		v.AddConfigPath(".")                    // Current directory
		v.AddConfigPath(os.ExpandEnv("~"))      // Home directory
		v.ReadInConfig()                        // Ignore error - config file is optional
	}

	// Extract configuration
	cfg := &Config{
		LogLevel:     v.GetString("log_level"),
		LogPlainText: v.GetBool("log_plain_text"),
	}

	// Initialize logger with loaded config
	logger.Initialize(cfg.LogLevel, cfg.LogPlainText)

	return nil
}

func isConfigFileNotFoundError(err error) bool {
	if err == nil {
		return false
	}
	return strings.Contains(err.Error(), "not found")
}
