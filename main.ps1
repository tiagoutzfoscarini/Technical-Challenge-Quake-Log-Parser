###

## Parameters
$inputPath = "source.txt"


# Read the input file
$content = Get-Content -Path $inputPath


# Parse input data
# Sample input data:
# 0:00 Kill: 1022 2 22: <world> killed Isgalamido by MOD_TRIGGER_HURT
# 0:15 Kill: 3 2 10: Isgalamido killed Dono da Bola by MOD_RAILGUN
# 1:00 Kill: 3 2 10: Isgalamido killed Zeh by MOD_RAILGUN

$players = @()
$allKills = @()

foreach ($line in $content) {
    if ($line -match "Kill:") {
        $timestamp, $rest = $line -split " Kill: "

        $killInfo = $rest -split ": "

        # Split <killer> killed <victim> by <method>
        $details = $killInfo[1] -split " killed "
        $killer = $details[0]
        $victimAndMethod = $details[1] -split " by "
        $victim = $victimAndMethod[0]
        $method = $victimAndMethod[1]

        # Store unique players (killer and victim)
        # <world> is not considered a player and should not appear in the output.
        if ($players -notcontains $killer -and $killer -ne "<world>") {
            $players += $killer
        }
        if ($players -notcontains $victim) {
            $players += $victim
        }

        # Store kills
        $allKills += @{
            Timestamp = $timestamp
            Killer = $killer
            Victim = $victim
            Method = $method
        }
    }
}

# Count kills by player
$killCounts = @{}
# add all players to killCounts with 0 kills
foreach ($player in $players) {
    $killCounts[$player] = 0
}

# Count each kill
# If <world> kills a player, that player’s kill count decreases by 1
foreach ($kill in $allKills) {
    if ($kill.Killer -ne "<world>") {
        $killCounts[$kill.Killer] += 1
    } else {
        $killCounts[$kill.Victim] -= 1
    }
}


## Output as JSON
# Sample:
# {
#   "players": ["Isgalamido", "Dono da Bola", "Zeh"],
#   "kills": {"Isgalamido": 2, "Dono da Bola": 0, "Zeh": 0}
# }
$outputJson = @{
    players = $players
    kills = $killCounts
}

# Final output for requirements
$outputJson | ConvertTo-Json -Depth 5
