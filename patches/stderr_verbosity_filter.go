// Copyright (C) 2026  Arkadiusz Dzięgielewski

// This file is part of mikrotik-tailscale

// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.

// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.

// You should have received a copy of the GNU General Public License
// along with this program.  If not, see <https://www.gnu.org/licenses/>.

// SPDX-License-Identifier: GPL-3.0-or-later

//go:build ts_omit_logtail

package main

// When logtail is compiled out (ts_omit_logtail), logpolicy is never
// installed (see run() in tailscaled.go: `if buildfeatures.HasLogTail`),
// so log.Printf output goes raw to stderr. Nothing parses the [v1]/[v2]
// verbosity tags Tailscale embeds in log messages, which means every
// verbose line (filter "Accept: TCP", "netcheck: [v1] report",
// "wg: [v2]" handshakes/keepalives) is printed regardless of --verbose.
//
// This restores the equivalent of logtail's StderrLevel=0 behavior:
// drop lines carrying a [v1]+ tag, unless TS_LOG_VERBOSITY is set to
// 1 or higher (runtime escape hatch for debugging — no rebuild needed).

import (
	"bytes"
	"log"
	"os"
)

var verboseLogTags = [][]byte{[]byte("[v1] "), []byte("[v2] "), []byte("[v3] ")}

type stderrVerbosityFilter struct{ w *os.File }

func (f stderrVerbosityFilter) Write(p []byte) (int, error) {
	for _, tag := range verboseLogTags {
		if bytes.Contains(p, tag) {
			// Claim success so the log package doesn't complain;
			// the line is intentionally discarded.
			return len(p), nil
		}
	}
	return f.w.Write(p)
}

func init() {
	if v := os.Getenv("TS_LOG_VERBOSITY"); v != "" && v != "0" {
		return
	}
	log.SetOutput(stderrVerbosityFilter{os.Stderr})
}
