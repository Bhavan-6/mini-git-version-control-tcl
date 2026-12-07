
# =====================================================
# MINI GIT VERSION CONTROL SYSTEM USING TCL
# =====================================================

# Repository directory
set repoDir ".mini_git"
set stagingDir "$repoDir/staging"
set commitsDir "$repoDir/commits"
set historyFile "$repoDir/history.txt"

# -----------------------------------------------------
# Utility: Check repository initialization
# -----------------------------------------------------

proc checkRepo {} {
    global repoDir

    if {![file isdirectory $repoDir]} {
        puts "Error: Repository not initialized!"
        puts "Use: init"
        return 0
    }

    return 1
}

# -----------------------------------------------------
# Initialize Repository
# -----------------------------------------------------

proc initRepo {} {
    global repoDir stagingDir commitsDir historyFile

    if {[file exists $repoDir]} {
        puts "Repository already initialized."
        return
    }

    file mkdir $stagingDir
    file mkdir $commitsDir

    set fp [open $historyFile w]
    close $fp

    puts "Mini Git repository initialized successfully!"
}

# -----------------------------------------------------
# Add File to Staging Area
# -----------------------------------------------------

proc addFile {filename} {
    global stagingDir

    if {![checkRepo]} {
        return
    }

    if {![file isfile $filename]} {
        puts "Error: File does not exist!"
        return
    }

    file copy -force $filename "$stagingDir/$filename"

    puts "File '$filename' added to staging area."
}

# -----------------------------------------------------
# Commit Changes
# -----------------------------------------------------

proc commitChanges {message} {
    global stagingDir commitsDir historyFile

    if {![checkRepo]} {
        return
    }

    set files [glob -nocomplain -directory $stagingDir *]

    if {[llength $files] == 0} {
        puts "Nothing to commit!"
        return
    }

    set commitID [clock seconds]
    set commitPath "$commitsDir/$commitID"

    file mkdir $commitPath

    foreach f $files {
        file copy -force $f "$commitPath/[file tail $f]"
    }

    set fp [open $historyFile a]
    puts $fp "$commitID|$message"
    close $fp

    puts "Commit successful!"
    puts "Commit ID: $commitID"
    puts "Message: $message"

    # Clear staging area
    foreach f $files {
        file delete -force $f
    }
}

# -----------------------------------------------------
# Display Repository Status
# -----------------------------------------------------

proc showStatus {} {
    global stagingDir commitsDir

    if {![checkRepo]} {
        return
    }

    puts "\n----- REPOSITORY STATUS -----"

    puts "\nStaged Files:"

    set staged [glob -nocomplain -directory $stagingDir *]

    if {[llength $staged] == 0} {
        puts "No staged files."
    } else {
        foreach f $staged {
            puts "[file tail $f]"
        }
    }

    puts "\nUntracked Files:"

    set tracked {}

    foreach commit [glob -nocomplain -directory $commitsDir *] {
        foreach f [glob -nocomplain -directory $commit *] {
            lappend tracked [file tail $f]
        }
    }

    set currentFiles [glob -nocomplain *]

    foreach f $currentFiles {
        if {[file isfile $f] &&
            $f ne "mini_git.tcl" &&
            [lsearch -exact $tracked $f] == -1 &&
            [lsearch -exact [lmap x $staged {file tail $x}] $f] == -1} {
            puts "$f"
        }
    }

    puts "\n-----------------------------"
}

# -----------------------------------------------------
# Display Commit History
# -----------------------------------------------------

proc showLog {} {
    global historyFile

    if {![checkRepo]} {
        return
    }

    set fp [open $historyFile r]
    set content [read $fp]
    close $fp

    if {$content eq ""} {
        puts "No commits available."
        return
    }

    puts "\n----- COMMIT HISTORY -----"

    foreach line [lreverse [split [string trim $content] "\n"]] {
        if {$line eq ""} {
            continue
        }

        set parts [split $line "|"]

        puts "\nCommit ID: [lindex $parts 0]"
        puts "Message: [lindex $parts 1]"
    }

    puts "\n--------------------------"
}

# -----------------------------------------------------
# Checkout Previous Commit
# -----------------------------------------------------

proc checkoutCommit {commitID} {
    global commitsDir

    if {![checkRepo]} {
        return
    }

    set commitPath "$commitsDir/$commitID"

    if {![file isdirectory $commitPath]} {
        puts "Error: Commit not found!"
        return
    }

    foreach f [glob -nocomplain -directory $commitPath *] {
        file copy -force $f [file tail $f]
    }

    puts "Checkout successful!"
    puts "Restored commit: $commitID"
}

# -----------------------------------------------------
# Compare Current File with Latest Commit
# -----------------------------------------------------

proc compareFile {filename} {
    global commitsDir

    if {![checkRepo]} {
        return
    }

    if {![file isfile $filename]} {
        puts "Error: File not found!"
        return
    }

    set commits [lsort -integer -decreasing \
        [glob -nocomplain -tails -directory $commitsDir *]]

    if {[llength $commits] == 0} {
        puts "No commits available."
        return
    }

    set latest [lindex $commits 0]
    set oldFile "$commitsDir/$latest/$filename"

    if {![file exists $oldFile]} {
        puts "File not found in latest commit."
        return
    }

    set fp1 [open $filename r]
    set current [read $fp1]
    close $fp1

    set fp2 [open $oldFile r]
    set previous [read $fp2]
    close $fp2

    if {$current eq $previous} {
        puts "No changes detected in $filename."
    } else {
        puts "Changes detected in $filename."
        puts "\n----- CURRENT CONTENT -----"
        puts $current
        puts "\n----- COMMITTED CONTENT -----"
        puts $previous
    }
}

# -----------------------------------------------------
# Help Command
# -----------------------------------------------------

proc showHelp {} {
    puts "\n========== MINI GIT HELP =========="
    puts "init                   - Initialize repository"
    puts "add <filename>         - Add a file"
    puts "commit <message>       - Commit changes"
    puts "status                 - Show repository status"
    puts "log                    - Show commit history"
    puts "checkout <commitID>    - Restore a commit"
    puts "diff <filename>        - Compare file changes"
    puts "help                   - Display help"
    puts "exit                   - Exit program"
    puts "==================================="
}

# -----------------------------------------------------
# Main Program
# -----------------------------------------------------

puts "\n===================================="
puts "       MINI GIT VERSION CONTROL"
puts "===================================="

puts "Type 'help' to see available commands."

while {1} {

    puts -nonewline "\nmini-git> "
    flush stdout

    if {[gets stdin command] < 0} {
        break
    }

    set command [string trim $command]

    if {$command eq ""} {
        continue
    }

    set operation [lindex $command 0]
    set argument [string trim [string range $command \
        [string length $operation] end]]

    switch -- $operation {

        init {
            initRepo
        }

        add {
            if {$argument eq ""} {
                puts "Usage: add <filename>"
            } else {
                addFile $argument
            }
        }

        commit {
            if {$argument eq ""} {
                puts "Usage: commit <message>"
            } else {
                commitChanges $argument
            }
        }

        status {
            showStatus
        }

        log {
            showLog
        }

        checkout {
            if {$argument eq ""} {
                puts "Usage: checkout <commitID>"
            } else {
                checkoutCommit $argument
            }
        }

        diff {
            if {$argument eq ""} {
                puts "Usage: diff <filename>"
            } else {
                compareFile $argument
            }
        }

        help {
            showHelp
        }

        exit {
            puts "Exiting Mini Git..."
            break
        }

        default {
            puts "Invalid command! Type 'help'."
        }
    }
}

# =====================================================
# END OF MINI GIT PROJECT
# =====================================================
