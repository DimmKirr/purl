package cmd

import (
	"github.com/DimmKirr/purl/internal/version"
	"github.com/pterm/pterm"
	"github.com/spf13/cobra"
)

var versionCmd = &cobra.Command{
	Use:   "version",
	Short: "Display version information",
	RunE: func(cmd *cobra.Command, args []string) error {
		pterm.DefaultBox.Println(version.FullVersionString())
		return nil
	},
}

func init() {
	rootCmd.AddCommand(versionCmd)
}
