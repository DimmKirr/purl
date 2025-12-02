package logger

import (
	"log/slog"
	"os"
	"strings"

	"github.com/pterm/pterm"
)

var (
	logger    *slog.Logger
	quietMode bool
)

func Initialize(logLevel string, logPlainText bool) {
	var level pterm.LogLevel

	switch strings.ToLower(logLevel) {
	case "debug":
		level = pterm.LogLevelDebug
	case "warn":
		level = pterm.LogLevelWarn
	case "error":
		level = pterm.LogLevelError
	default:
		level = pterm.LogLevelInfo
	}

	ptermLogger := &pterm.Logger{
		Level:     level,
		Formatter: pterm.LogFormatterColorful,
		Writer:    os.Stdout,
	}
	if logPlainText {
		ptermLogger.Formatter = pterm.LogFormatterJSON
	}

	handler := pterm.NewSlogHandler(ptermLogger)
	logger = slog.New(handler)
}

func SetQuietMode(quiet bool) {
	quietMode = quiet
}

func Info(msg string, args ...any) {
	if !quietMode && logger != nil {
		logger.Info(msg, args...)
	}
}

func Debug(msg string, args ...any) {
	if !quietMode && logger != nil {
		logger.Debug(msg, args...)
	}
}

func Warn(msg string, args ...any) {
	if !quietMode && logger != nil {
		logger.Warn(msg, args...)
	}
}

func Error(msg string, args ...any) {
	if logger != nil {
		logger.Error(msg, args...)
	}
}

func Fatal(msg string, args ...any) {
	if logger != nil {
		logger.Error(msg, args...)
	}
	os.Exit(1)
}
