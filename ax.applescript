-- Prints every window of Raycast with its buttons and static texts, so the run log shows what is on screen.
on run
  set out to ""
  tell application "System Events"
    if not (exists process "Raycast") then return "no Raycast process"
    tell process "Raycast"
      repeat with w in windows
        set out to out & "WINDOW " & (name of w as text) & linefeed
        try
          repeat with e in (entire contents of w)
            try
              set r to role of e
              if r is in {"AXButton", "AXStaticText", "AXTextField", "AXCheckBox", "AXLink"} then
                set t to ""
                try
                  set t to (title of e as text)
                end try
                if t is "" then
                  try
                    set t to (value of e as text)
                  end try
                end if
                if t is "" then
                  try
                    set t to (description of e as text)
                  end try
                end if
                set out to out & "  " & r & ": " & t & linefeed
              end if
            end try
          end repeat
        end try
      end repeat
    end tell
  end tell
  return out
end run
