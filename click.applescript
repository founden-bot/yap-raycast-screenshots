-- Clicks the first button in Raycast's windows whose title is one of the given words (first-run screens).
on run argv
  tell application "System Events"
    if not (exists process "Raycast") then return "no Raycast process"
    tell process "Raycast"
      repeat with w in windows
        try
          repeat with e in (entire contents of w)
            try
              if role of e is "AXButton" then
                set t to ""
                try
                  set t to (title of e as text)
                end try
                if t is "" then
                  try
                    set t to (description of e as text)
                  end try
                end if
                repeat with a in argv
                  if t is (a as text) then
                    click e
                    return "clicked " & t
                  end if
                end repeat
              end if
            end try
          end repeat
        end try
      end repeat
    end tell
  end tell
  return "nothing to click"
end run
