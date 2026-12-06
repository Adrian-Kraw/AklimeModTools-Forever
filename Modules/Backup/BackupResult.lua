-- Modules/Backup/BackupResult.lua
-- Result record that every apply function of the backup returns.
-- ok counts what was placed or was already correct, failed what did not work.
-- details holds readable lines about the failures, capped to stay short.

AklimeMod_BackupResult = {}
local Result = AklimeMod_BackupResult

local MAX_DETAILS = 12

function Result.New()
    return { ok = 0, failed = 0, details = {}, needsReload = false }
end

function Result.AddOk(result)
    result.ok = result.ok + 1
end

function Result.AddFailed(result, detail)
    result.failed = result.failed + 1
    if detail and #result.details < MAX_DETAILS then
        result.details[#result.details + 1] = detail
    end
end
