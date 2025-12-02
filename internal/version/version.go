package version

import (
	"fmt"
	"runtime/debug"
)

var GitCommit string
var Version = "0.0.0"

func GetVersion() string {
	if b, ok := debug.ReadBuildInfo(); ok && len(b.Main.Version) > 0 {
		return b.Main.Version
	}
	return Version
}

func FullVersionString() string {
	var v string
	v = fmt.Sprintf("%s", Version)

	if GitCommit != "" {
		v = v + fmt.Sprintf(" (%s)", GitCommit)
	}

	return v
}
