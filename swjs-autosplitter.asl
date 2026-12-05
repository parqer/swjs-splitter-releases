// swjs-splitter: LiveSplit auto-splitter for Star Wars Jedi: Survivor (PC, Steam)
// https://github.com/parqer/swjs-splitter-releases
// Version: 1.0.2
// License: MIT (LICENSE in https://github.com/parqer/swjs-splitter-releases)
//
// READ-ONLY. This script must never write to the game's memory: no WriteBytes,
// WriteValue, AllocateMemory, FreeMemory, Suspend/Resume or code patching.
// The previous Survivor splitter patched game code and crashed the game on saves.
// Credit: inspired by Xero's Jedi: Survivor load remover and auto-splitter
// (github.com/jonetiz/JediSurvivor-Autosplitter). This is a separate, read-only
// implementation and doesn't use his code.
//
// Uses only what ships with LiveSplit: no asl-help or other add-on libraries.
// Silent: no log file, no debug output. For research logging use swjs-autosplitter-research.asl.
//
// Evidence for every offset and rule: research/findings.md.

state("JediSurvivor") {}

startup
{
    // ---- Settings ----
    // Every split point has a permanent ID "<planet>_<point>" (cor_ / kob_ / tan_ / end_).
    // Each route group lists the points it uses, as setting IDs "<route>__<point>". A point is
    // active if it's ticked under ANY ticked route (LiveSplit treats the children of an
    // unticked parent as unticked). A point listed under several routes is still ONE split.
    settings.Add("opts", true, "Options");
    settings.Add("opt_med_leave", false, "Meditation splits: split when LEAVING (pressing exit on the meditation menu). Unticked = when SITTING down", "opts");
    settings.Add("opt_quit_relog", false, "Quit-out splits: split when the RELOG finishes loading. Unticked = when QUITTING out", "opts");
    settings.Add("opt_all_travels", true, "All planet travels: split EVERY time you leave a planet. Coruscant = final Coruscant cutscene (takeoff) skipped or ends; every other planet = hyperspace loads", "opts");

    // Every split point: { id, label }. (GUESS) = 1 sample / not confirmed live.
    var points = new string[][] {
        new string[] { "cor_tinbin",              "TinBin: elevator cutscene starts" },
        new string[] { "cor_saber",               "Saber: elevator cutscene ends (Senator cutscene starts)" },
        new string[] { "cor_tutorial_combat",     "Tutorial Combat: end-of-combat cutscene skipped or ends" },
        new string[] { "cor_nft",                 "NFT: drop-down cutscene into the Rooftops area starts" },
        new string[] { "cor_early_bode",          "Early Bode: the Bode meetup cutscene skipped or ends" },
        new string[] { "cor_focus",               "Focus (NJ): the Focus ability is unlocked, on Coruscant" },
        new string[] { "cor_skills",              "Skills (NJ+): leaving the meditation menu after buying skills" },
        new string[] { "cor_slow",                "Slow: getting Force Slow" },
        new string[] { "cor_slow_deathwarp",      "Slow (Death Warp): Coruscant finishes reloading after a death, after Early Bode" },
        new string[] { "cor_k405",               "K-405: killing blow (boss meter changes state, on Coruscant)" },
        new string[] { "cor_cable",               "Cable: Ascension Cable pickup cutscene starts" },
        new string[] { "cor_yacht_skip",          "Yacht Skip: Freight Handling Depot area loads" },
        new string[] { "cor_ninth_sister_skip",   "Ninth Sister Skip: elevator loading trigger" },
        new string[] { "cor_lamp_jump",           "Lamp Jump: the Hangar area-name pop-up appears" },
        new string[] { "cor_cable_skip",          "Cable Skip: the Hangar area-name pop-up appears" },
        new string[] { "cor_mantis",              "Mantis: sitting at the cockpit (landing cutscene starts)" },
        new string[] { "kob_southern_reach",      "Southern Reach: meditation point (sit or leave: see Options)" },
        new string[] { "kob_botw",                "BOTW: overview cutscene after Southern Reach skipped or ends" },
        new string[] { "kob_early_tanalorr",      "Early Tanalorr (ET/EET): Tanalorr unlock cutscene skipped or ends" },
        new string[] { "kob_koob",                "KOOB: loading trigger" },
        new string[] { "kob_forest_skip",         "Forest Skip: loading trigger" },
        new string[] { "kob_rehab_tower",         "Rehab Tower: meditation point (sit or leave: see Options)" },
        new string[] { "kob_rehab_tower_quitout", "Rehab Tower: quit-out (quit or relog: see Options)" },
        new string[] { "kob_kobolorr_start",      "Kobolorr Start: fast travel confirmed from the map" },
        new string[] { "kob_kobolorr_end",        "Kobolorr End: quit-out (quit or relog: see Options)" },
        new string[] { "kob_relter_start",        "Relter Tame Start: the trigger just before the taming cutscene" },
        new string[] { "kob_relter",              "Relter Tame End: taming cutscene finishes after you skip it" },
        new string[] { "kob_fake_tanalorr_start", "Fake Tanalorr Start: Tanalorr's first area loads while on Koboh" },
        new string[] { "kob_fake_tanalorr_end",   "Fake Tanalorr End: the Dagan Gera fight's intro cutscene starts" },
        new string[] { "kob_dagan1",              "Dagan Gera 1: killing blow (the cutscene it starts)" },
        new string[] { "kob_nekko_tame_start",    "Nekko Tame Start: the tame button press" },
        new string[] { "kob_nekko_tame",          "Nekko Tame End: you can move again after the taming animation" },
        new string[] { "kob_mantis_flyby",        "Mantis Flyby: the Mantis return cutscene starts" },
        new string[] { "kob_foothill_falls",      "Foothill Falls: area-name pop-up" },
        new string[] { "kob_mountain_ascent",     "Mountain Ascent: area-name pop-up" },
        new string[] { "kob_fogged_expanse",      "Fogged Expanse: area-name pop-up" },
        new string[] { "kob_imperial_post",       "Imperial Post Completion: elevator up past Rick's spot" },
        new string[] { "kob_observatory",         "Summit Ridge (was Observatory): mountain areas unload, about 6 s after grappling to the observatory" },
        new string[] { "kob_dagan3_start",        "Dagan 3 Start: fight intro cutscene starts" },
        new string[] { "kob_dagan3_phase1",       "Dagan 3 Phase 1: phase-1 cutscene starts" },
        new string[] { "kob_dagan3_phase2",       "Dagan 3 Phase 2: phase-2 cutscene starts" },
        new string[] { "kob_dagan3",              "Dagan 3: killing blow (defeat cutscene starts)" },
        new string[] { "kob_viscid_bog",          "Viscid Bog: area-name pop-up, the first one of the run in that area" },
        new string[] { "kob_lucrehulk_core",      "Lucrehulk Core: meditation point (sit or leave: see Options)" },
        new string[] { "kob_lucrehulk",           "Lucrehulk: Lucrehulk exit cutscene starts" },
        new string[] { "kob_lift_slam",           "Lift/Slam: Lift/Slam cutscene skipped or ends" },
        new string[] { "jed_archive",             "Archive: hideout arrival cutscene skipped or ends" },
        new string[] { "jed_intended_cere",       "Intended Cere (death warp): Jedha finishes reloading after a death, after the desert fight cutscene" },
        new string[] { "jed_siege",               "Siege: Cere-reaches-the-Mantis cutscene skipped or ends" },
        new string[] { "jed_vader_start",         "Darth Vader Start: fight cutscene starts" },
        new string[] { "jed_vader_phase1",        "Darth Vader Phase 1: 2nd fight cutscene starts" },
        new string[] { "jed_vader_phase2",        "Darth Vader Phase 2: 3rd fight cutscene starts" },
        new string[] { "jed_vader",               "Darth Vader (Phase 3): killing blow (4th fight cutscene starts)" },
        new string[] { "nov_dark_side_slow",      "Dark Side Slow: the Dark Side ability is unlocked, on Nova Garon" },
        new string[] { "nov_hangar_start",        "Hangar Fight Start: loading trigger" },
        new string[] { "nov_hangar_end",          "Hangar Fight End: cutscene after the fight starts" },
        new string[] { "kob_tanalorr",            "Tanalorr: Tanalorr unlock cutscene skipped or ends (same cutscene as ET)" },
        new string[] { "kob_nekko_warp2",         "Nekko Warp (after Tanalorr): fast travel confirmed from the map, after the Tanalorr unlock cutscene" },
        new string[] { "tan_bode_start",          "Bode Fight Start: fight intro cutscene skipped or ends" },
        new string[] { "tan_bode_phase1",         "Bode phase 1: Bode's health bar reaches 75% (the phase-1 health break)" },
        new string[] { "tan_bode_phase2",        "Bode phase 2: phase-2 cutscene skipped or ends" },
        new string[] { "tan_bode_phase3",         "Bode phase 3: phase-3 cutscene skipped or ends" },
        new string[] { "end_bode_gg",             "Bode / GG (end): final cutscene finishes after you skip it (splash screen)" },
    };
    var labelOf = new Dictionary<string, string>();
    var allPoints = new List<string>();
    foreach (string[] pt in points) { labelOf[pt[0]] = pt[1]; allPoints.Add("-" + pt[0]); }

    // Routes: { route id, label, ticked by default ("1"/"0"), points in route order; a leading
    // "-" = listed but unticked by default }. Custom lists every point, all unticked.
    var routeDefs = new string[][] {
        new string[] { "anyr", "Any% Restricted", "1",
            "cor_tinbin -cor_saber -cor_tutorial_combat -cor_skills cor_early_bode -cor_k405 cor_cable -cor_yacht_skip -cor_ninth_sister_skip -cor_lamp_jump -cor_mantis " +
            "kob_southern_reach -kob_botw kob_early_tanalorr -kob_koob kob_rehab_tower -kob_rehab_tower_quitout -kob_kobolorr_start kob_kobolorr_end " +
            "-tan_bode_start -tan_bode_phase1 -tan_bode_phase2 -tan_bode_phase3 end_bode_gg" },
        new string[] { "netr", "No Early Tanalorr - Restricted (NJ and NJ+; NJ+-only splits are marked (NJ+)). Planet exits (Koboh 1, Jedha, Nova Garon, Koboh 2) come from Options: All planet travels.", "0",
            "cor_tinbin -cor_saber -cor_tutorial_combat -cor_skills cor_early_bode cor_focus -cor_slow cor_slow_deathwarp -cor_k405 cor_cable -cor_yacht_skip -cor_ninth_sister_skip -cor_lamp_jump -cor_mantis -kob_botw " +
            "-kob_relter_start kob_relter -kob_fake_tanalorr_start -kob_fake_tanalorr_end -kob_dagan1 -kob_nekko_tame_start kob_nekko_tame -kob_mantis_flyby -kob_foothill_falls -kob_mountain_ascent -kob_fogged_expanse kob_imperial_post -kob_observatory " +
            "-kob_dagan3_start -kob_dagan3_phase1 -kob_dagan3_phase2 kob_dagan3 -kob_viscid_bog -kob_lucrehulk_core kob_lucrehulk kob_lift_slam " +
            "jed_archive jed_intended_cere jed_siege -jed_vader_start -jed_vader_phase1 -jed_vader_phase2 jed_vader nov_dark_side_slow -nov_hangar_start -nov_hangar_end kob_tanalorr -kob_nekko_warp2 " +
            "-tan_bode_start -tan_bode_phase1 -tan_bode_phase2 -tan_bode_phase3 end_bode_gg" },
        new string[] { "anyu", "Any% Unrestricted", "0",
            "cor_tinbin -cor_saber -cor_tutorial_combat -cor_skills cor_nft -cor_cable_skip -cor_mantis " +
            "kob_southern_reach -kob_botw kob_early_tanalorr -kob_koob -kob_forest_skip kob_rehab_tower -kob_rehab_tower_quitout -kob_kobolorr_start kob_kobolorr_end " +
            "-tan_bode_start -tan_bode_phase1 -tan_bode_phase2 -tan_bode_phase3 end_bode_gg" },
        new string[] { "custom", "Custom: every split point (tick the ones you want)", "0", string.Join(" ", allPoints) },
    };
    var routeIds = new Dictionary<string, List<string>>();  // point -> its setting IDs
    settings.Add("routes", true, "Route: tick ONE (its splits are listed under it)");
    foreach (string[] rt in routeDefs)
    {
        settings.Add(rt[0], rt[2] == "1", rt[1], "routes");
        foreach (string tok in rt[3].Split(new char[] { ' ' }, StringSplitOptions.RemoveEmptyEntries))
        {
            bool tickDefault = !tok.StartsWith("-");
            string pointId = tickDefault ? tok : tok.Substring(1);
            string settingId = rt[0] + "__" + pointId;
            settings.Add(settingId, tickDefault, labelOf[pointId], rt[0]);
            List<string> idList;
            if (!routeIds.TryGetValue(pointId, out idList)) { idList = new List<string>(); routeIds[pointId] = idList; }
            idList.Add(settingId);
        }
    }
    vars.RouteIds = routeIds;

    // Meditation splits: { point, levels that must ALL be loaded at that moment ('|'-separated) }.
    // Which meditation point it is comes from the areas loaded around it.
    vars.MedSplits = new string[][] {
        new string[] { "kob_southern_reach", "COW_World|CAN600_Col" },
        new string[] { "kob_rehab_tower",    "COW_World|FOR200_Col|FOR250_Col" }, // confirmed live 2026-11-18
        new string[] { "kob_lucrehulk_core", "COW_World|HULK450_Col" },           // (confirmed live 2026-12-02 in sit mode, targeted test; earlier: 1 press: sit -6.4 s, leave -1.4 s; the only meditation with HULK450_Col in the 2026-11-24 run)
    };

    // Cutscene-based splits: { point, cutscene actor name(s) separated by '|', edge }.
    // edge "start" = playing 0 -> 1, "stop" = playing 1 -> 0 (ended or skipped; when skipped,
    // the game plays the last few seconds and stops again ~4 s later), "stop2" = that second
    // stop. Each split fires once per run.
    vars.CutSplits = new string[][] {
        new string[] { "cor_tinbin",          "Coru_ElevatorFull|Coru_ElevatorSolo", "start" },
        new string[] { "cor_saber",           "COR_Senator_Master",                  "start" },
        new string[] { "cor_tutorial_combat", "COR_Engines_Master",                  "stop"  },
        new string[] { "cor_early_bode",      "COR_MeetBode_Master",                 "stop"  },
        new string[] { "cor_slow",            "Hero_FallBombTutorial_Master",        "stop"  }, // GUESS (1 run, no press)
        new string[] { "cor_cable",           "COR_Grapple_Master",                  "start" },
        new string[] { "cor_nft",             "LS_CORU200_CeilingCrash_Master",      "start" }, // confirmed live 2026-11-30 (1 press, -1.4 s; auto-split in 2 later targeted tests)
        new string[] { "cor_mantis",          "COW_CrashLandingSpaceIntro_Master",   "start" },
        new string[] { "kob_botw",            "COW_Mosey_Master",                    "stop"  },
        new string[] { "kob_early_tanalorr",  "COW_AllAboutThatZee_Master",          "stop"  },
        new string[] { "kob_relter_start",    "COW_GliderAcquire_CamIntro",          "start" }, // confirmed live 2026-12-01 (2 targeted tests; developer's pick, 2026-11-23)
        new string[] { "kob_relter",          "COW_BeastTameOutro_Master",           "stop2" }, // GUESS (1 run)
        new string[] { "kob_mantis_flyby",    "Sequence_COW_mantisReturn",           "start" }, // GUESS (1 press, -1.1 s; starts once in each of 4 logs)
        new string[] { "kob_fake_tanalorr_end", "COW_ObservatoryFight_Master",       "start" }, // (confirmed live 2026-12-01, targeted test; earlier: 1 run, -4.4 s vs press)
        new string[] { "kob_dagan1",          "COW_ObservatoryFight_Clash_Master",   "start" }, // (confirmed live 2026-12-01, targeted test; earlier: 1 run, -1.4 s vs press; boss HP 14% -> 1% at the same instant)
        new string[] { "kob_dagan3_start",    "COW_DaganRematchIntro_Master",        "start" }, // (confirmed live 2026-12-02, targeted test; earlier: 2 presses: -0.3 s, -9.8 s; developer's pick)
        new string[] { "kob_dagan3_phase1",   "COW_DaganRematchIntro_Phase1_Master", "start" }, // (confirmed live 2026-12-02, targeted test; earlier: 2 presses: -1.3 s, -2.4 s)
        new string[] { "kob_dagan3_phase2",   "COW_DaganRematchIntro_Phase2_GrandMaster", "start" }, // (confirmed live 2026-12-02, targeted test; earlier: 2 presses: -1.1 s, -1.2 s)
        new string[] { "kob_dagan3",          "COW_DaganDefeated_GrandMaster",       "start" }, // GUESS (2 runs: -1.4 s, -2.2 s vs press)
        new string[] { "kob_lucrehulk",       "COW_LucrehulkExit_GrandMaster",       "start" }, // GUESS (1 run)
        new string[] { "kob_lift_slam",       "COW_LiftSlam_Master",                 "stop"  }, // GUESS (1 run)
        new string[] { "jed_archive",         "JED_HideoutArrival_Master",           "stop"  }, // GUESS (1 run)
        new string[] { "jed_siege",           "JED_CereReachesMantis_Master",        "stop"  }, // GUESS (1 run)
        new string[] { "jed_vader_start",     "JED_ArchiveBattle_Master",            "start" }, // (confirmed live 2026-12-02, targeted test; earlier: 1 press, -0.9 s)
        new string[] { "jed_vader_phase1",    "JED_ArchiveBattle_Part2_Master",      "start" }, // (confirmed live 2026-12-02, targeted test; earlier: 1 press, -1.3 s)
        new string[] { "jed_vader_phase2",    "JED_ArchiveBattle_Part3_Master",      "start" }, // (confirmed live 2026-12-02, targeted test; earlier: 1 press, -1.2 s)
        new string[] { "jed_vader",           "JED_ArchiveBattle_Part4_Master",      "start" }, // (confirmed live 2026-12-02, targeted test; earlier: 1 press, -1.8 s; boss HP 12% -> 6% the same instant)
        new string[] { "nov_hangar_end",      "NOV_Wreckage_Master",                 "start" }, // accepted by the developer 2026-11-30 without a live split (1 press, -0.3 s; starts once in each of 2 logs)
        new string[] { "kob_tanalorr",        "COW_AllAboutThatZee_Master",          "stop"  }, // GUESS (runner: same cutscene as ET)
        new string[] { "tan_bode_start",      "TAN_Duel_Phase1_Master",              "stop"  }, // confirmed live 2026-11-18
        new string[] { "tan_bode_phase2",    "TAN_Duel_Phase2_Master",              "stop"  },
        new string[] { "tan_bode_phase3",     "TAN_Duel_Phase3_Master",              "stop"  },
        new string[] { "end_bode_gg",         "TAN_Pyre_GrandMaster",                "stop2" },
    };

    // Area-based splits: { point, level name, "load" | "unload", planet world that must still be
    // loaded, optional: levels that must NOT be loaded ('|') }. The world check stops a
    // death/reload/quit teardown from triggering them.
    vars.LevelSplits = new string[][] {
        new string[] { "cor_yacht_skip",        "CORU550_Col",    "load",   "CORU_World" },
        new string[] { "cor_ninth_sister_skip", "CORU800_Col",    "load",   "CORU_World" },
        new string[] { "kob_imperial_post",     "MNT900_Col",     "load",   "COW_World"  }, // GUESS (-5.7 s, 1 run)
        new string[] { "kob_fake_tanalorr_start", "TAN100_Col", "load", "COW_World"  }, // (confirmed live 2026-12-01, targeted test; earlier: +0.15 s, 1 run)
        new string[] { "kob_observatory",       "MNT_Global_Snd", "unload", "COW_World"  }, // GUESS (+5.8 s, 1 run)
        new string[] { "nov_hangar_start",      "ISB450_Col",     "unload", "ISB_World"  }, // confirmed live 2026-11-30 (1 press, -2.9 s; unloads once in each of 2 logs)
        new string[] { "kob_forest_skip",       "FOR125_Col",     "load",   "COW_World", "FOR_Shared" }, // confirmed live 2026-11-30 (1 press, -0.6 s; FOR_Shared loads 0.2 s later. FOR125_Col also loads in 4 Any% R runs, always with FOR_Shared already loaded)
    };

    // Boss-kill splits: the live boss meter's +0x188 goes 1 -> 2 (killing blow).
    // { point, planet world that must be loaded, cutscene that must have STARTED this run ("" = none) }.
    vars.BossSplits = new string[][] {
        new string[] { "cor_k405",   "CORU_World", "" },
    };

    // Death warps: a planet world unloads and loads back with no title screen or hyperspace in
    // between (same world object; the areas stream out and back in). Splits when it's back.
    // { point, planet world, cutscene that must have STOPPED earlier this run }.
    vars.DeathSplits = new string[][] {
        new string[] { "cor_slow_deathwarp", "CORU_World", "COR_MeetBode_Master" },        // GUESS (1 run)
        new string[] { "jed_intended_cere",  "JED_World",  "JED_DesertFight_Pt2_Master" }, // GUESS (1 run)
    };

    // Leaving a planet: hyperspace (HYP_World) loads while the planet's world is loaded.
    // { point, planet world being left, which time this run (1 = first) }.
    vars.ExitSplits = new string[][] {
        // None in the release (developer, 2026-12-02): All planet travels covers leaving planets.
        // The research script keeps the per-planet leave points (kob_leave1, jed_leave1, ...).
    };

    // Health-bar splits: the live boss bar (UI_BossMeter_Bar_C) float at +0x338 (Bode's health
    // fraction, 1.0 = full: GUESS) drops to or below a threshold.
    // { point, planet world that must be loaded, cutscene that must have STARTED this run, threshold }.
    vars.HealthSplits = new string[][] {
        new string[] { "tan_bode_phase1", "TAN_World", "TAN_Duel_Phase1_Master", "0.75" }, // confirmed live 2026-11-18 (fires 1-2 s before the runner's phase-break press)
    };

    // Skills: the meditation menu closes (+0x0C3 -> 01) after at least one skill was bought in it
    // (a new UI_SkillTree_AbilityAcquire_C widget appeared while it was open).
    // { point, planet world that must be loaded }.
    vars.SkillSplits = new string[][] {
        new string[] { "cor_skills", "" }, // confirmed live 2026-12-02, targeted test (earlier: 1 run, +0.3 s). Planet "" = any planet (developer, 2026-12-02; was Coruscant only)
    };

    // Ability-unlock splits (GUESS): a tag appears in the player's owned upgrades list
    // (BP_SwPlayerState_C +0x3B0: an array of 8-byte gameplay-tag names, count at +0x3B8) that
    // wasn't in it on the previous read of the same player state. The first read of a player
    // state (new game, reload, quit-out) only records what's already owned.
    // { point, tag name, planet world that must be loaded }.
    vars.TagSplits = new string[][] {
        new string[] { "cor_focus", "HeroUpgrades.CiGUnlocked", "CORU_World" },
        new string[] { "nov_dark_side_slow", "HeroUpgrades.DarkMode", "ISB_World" },  // confirmed live 2026-11-30 (targeted test; 1 earlier press, -3.4 s)
    };

    // Area-name pop-up splits (GUESS): a new UI_LocationStamp_C widget (the area-name pop-up)
    // appears while every "loaded" level is loaded and none of the "not loaded" ones are.
    // A fast watcher (every ~100 ms) looks for new pop-ups only while a rule's levels match.
    // { point, levels that must be loaded ('|'), levels that must NOT be loaded ('|') }.
    vars.StampSplits = new string[][] {
        new string[] { "cor_lamp_jump", "CORU_World|CORU700_Col|CORU800_Col", "CORU600_Col" }, // GUESS (2 runs; 1 press, +0.45 s)
        new string[] { "cor_cable_skip", "CORU_World|CORU700_Col|CORU800_Col", "CORU600_Col" }, // Lamp Jump's rule fired live after a Cable Skip, 2026-11-30 (developer: it worked)
        new string[] { "kob_foothill_falls",  "COW_World|MNT050_Col|MNT100_Col",             "MNT500_Col" },             // GUESS (1 press, slow scan +0.7 s)
        new string[] { "kob_mountain_ascent", "COW_World|MNT100_Col|MNT500_Col|MNT700_Col",  "MNT050_Col|MNT800_Col" },  // GUESS (1 press, slow scan -1.5 s; MNT100 required again 2026-11-24, developer: a missed pop-up means no split)
        new string[] { "kob_fogged_expanse",  "COW_World|MNT500_Col|MNT700_Col|MNT800_Col", "MNT900_Col" },             // GUESS (no press; developer picked the pop-up)
        new string[] { "kob_viscid_bog",      "COW_World|HULK050_Col|HULK100_Col|HULK125_Col|TAR100_Col", "HULK150_Col" }, // GUESS (no press; developer picked the pop-up, 2026-11-23 21:25:54; the same areas come with every later pop-up there, so only the first of the run counts)
    };

    // Nekko Tame splits (confirmed live: End 2026-11-24, Start 2026-12-01): a byte on a Nekko's AI controller (AI_CON_Mount_Raptor_C)
    // changes. Any Nekko counts, but only the run's first tame (developer, 2026-11-24): the
    // first controller whose start byte flips while the timer runs on Koboh is the tamed one,
    // and only its end byte fires the end. Another Nekko's controller can flip the end byte
    // while its area unloads (2026-11-24 test). The first row is the start.
    // { point, offset on the AI controller (hex), from, to }.
    vars.MountSplits = new string[][] {
        new string[] { "kob_nekko_tame_start", "548", "0", "1" }, // (confirmed live 2026-12-01, targeted test; earlier: scripted Nekko 2 attempts, -0.02 s vs press; ordinary Nekko 1 attempt, +0.23 s)
        new string[] { "kob_nekko_tame",       "158", "1", "0" }, // GUESS (16.05 s after the start on both kinds; ordinary Nekko 1 attempt, -0.75 s vs press)
    };

    // Split points already used this run (each fires at most once per run).
    vars.Done = new HashSet<string>();
    vars.NextInitTry = 0L;  // throttle for init retries while the game is still starting
    vars.CutStops = new Dictionary<string, int>();  // cutscene name -> stops this run
    vars.CutSeen = new HashSet<string>();           // "start:<cutscene>" / "stop:<cutscene>" seen this run
    vars.PlanetExits = new Dictionary<string, int>();  // planet world -> times left this run
    vars.WorldGone = new HashSet<string>();         // planet worlds unloaded that may be a death reload
    // Quit-out / relog tracking (GUESSES). RelogKind: "rehab" / "kobolorr" after a matching
    // quit-out; RelogState: 1 = quit seen, 2 = relog loading (title world unloaded).
    vars.RelogKind = "";
    vars.RelogState = 0;
    vars.TtlAddedAt = DateTime.MinValue; // when the title-screen world last loaded (quit-out check)
    vars.For200AddedAt = DateTime.MinValue; // when FOR200_Col last loaded (KOOB check)
    vars.Rel560 = -1;
    vars.StartNow = false;
    vars.SplitNow = false;
    vars.LastPhase = timer.CurrentPhase;
}

init
{
    // If the game is still starting up, the engine objects don't exist yet: init throws and
    // LiveSplit retries it. Throttle the (slow) scans to one attempt every 3 seconds.
    if (DateTime.UtcNow.Ticks < (long)vars.NextInitTry) throw new Exception("swjs: waiting to retry init");
    vars.NextInitTry = DateTime.UtcNow.Ticks + TimeSpan.FromSeconds(3).Ticks;    var module = modules.First();
    IntPtr baseAddr = module.BaseAddress;

    // ---- Names table (FNamePool, UE 4.23+) ----
    // Blocks[8192] pointers at +0x10. A name index = block (high 16 bits) + offset/2 (low 16).
    // Entry: 2-byte header (bit 0 = wide, bits 6-15 = length), then the characters.
    Func<IntPtr, int, string> NameFromPool = (pool, index) =>
    {
        int block = index >> 16;
        int offset = (index & 0xFFFF) * 2;
        if (block < 0 || block >= 8192) return null;
        IntPtr blockPtr = game.ReadPointer(pool + 0x10 + block * 8);
        if (blockPtr == IntPtr.Zero) return null;
        byte[] hdr = game.ReadBytes(blockPtr + offset, 2);
        if (hdr == null) return null;
        int header = BitConverter.ToUInt16(hdr, 0);
        bool wide = (header & 1) != 0;
        int len = header >> 6;
        if (len <= 0 || len > 1024) return null;
        byte[] chars = game.ReadBytes(blockPtr + offset + 2, wide ? len * 2 : len);
        if (chars == null) return null;
        return wide ? System.Text.Encoding.Unicode.GetString(chars) : System.Text.Encoding.ASCII.GetString(chars);
    };

    var scanner = new SignatureScanner(game, baseAddr, module.ModuleMemorySize);
    // Each pattern ends in an instruction with a 4-byte address relative to the next one.
    Func<string, List<IntPtr>> Resolve = pattern =>
    {
        var found = new List<IntPtr>();
        foreach (IntPtr hit in scanner.ScanAll(new SigScanTarget(3, pattern)))
            found.Add(hit + 4 + game.ReadValue<int>(hit));
        return found.Distinct().ToList();
    };

    // Names table: name #0 must be "None".
    IntPtr namePool = IntPtr.Zero;
    foreach (string pat in new string[] {
        "48 8D 0D ?? ?? ?? ?? E8 ?? ?? ?? ?? C6 05 ?? ?? ?? ?? 01 0F 10 03",
        "4C 8D 05 ?? ?? ?? ?? EB 16 48 8D 0D ?? ?? ?? ?? E8",
        "48 8D 05 ?? ?? ?? ?? EB 13 48 8D 0D ?? ?? ?? ?? E8" })
    {
        foreach (IntPtr t in Resolve(pat))
            if (namePool == IntPtr.Zero && NameFromPool(t, 0) == "None") namePool = t;
        if (namePool != IntPtr.Zero) break;
    }

    // Name and class name of a UObject (class pointer at +0x10, name index at +0x18).
    Func<IntPtr, string> ObjName = objPtr =>
        (objPtr == IntPtr.Zero || namePool == IntPtr.Zero) ? null
        : NameFromPool(namePool, game.ReadValue<int>(objPtr + 0x18));
    Func<IntPtr, string> ClassName = objPtr2 =>
        objPtr2 == IntPtr.Zero ? null : ObjName(game.ReadPointer(objPtr2 + 0x10));

    // World pointer: the object it points to must be of class "World".
    IntPtr gworld = IntPtr.Zero;
    foreach (IntPtr t in Resolve("48 8B 1D ?? ?? ?? ?? 48 85 DB 74 ?? 41 B0 01"))
        if (gworld == IntPtr.Zero && ClassName(game.ReadPointer(t)) == "World") gworld = t;

    vars.Pool = namePool;
    vars.GWorld = gworld;

    // Find the loaded-levels array in the world object: the array whose first item is a "Level".
    Func<IntPtr, int> FindLevelsArray = worldPtr =>
    {
        for (int off = 0x28; off < 0x800; off += 8)
        {
            IntPtr data = game.ReadPointer(worldPtr + off);
            int count = game.ReadValue<int>(worldPtr + off + 8);
            int max = game.ReadValue<int>(worldPtr + off + 12);
            if (data == IntPtr.Zero || count <= 0 || count > max || max > 4096) continue;
            if (ClassName(game.ReadPointer(data)) == "Level") return off;
        }
        return -1;
    };
    vars.FindLevelsArray = FindLevelsArray;

    // The loaded-levels array as raw bytes (one pointer per level): one read per tick.
    Func<IntPtr, int, byte[]> ReadLevelPtrs = (worldPtr2, arrOff) =>
    {
        IntPtr arr = game.ReadPointer(worldPtr2 + arrOff);
        int cnt = game.ReadValue<int>(worldPtr2 + arrOff + 8);
        if (arr == IntPtr.Zero || cnt <= 0 || cnt > 4096) return new byte[0];
        return game.ReadBytes(arr, cnt * 8) ?? new byte[0];
    };
    vars.ReadLevelPtrs = ReadLevelPtrs;

    // Level names from the raw array: each Level's outer object (+0x20) is named after its map.
    // Names are cached by name index (a name index's text never changes), so each level costs
    // two small reads instead of five.
    var levelNameCache = new Dictionary<int, string>();
    Func<byte[], List<string>> NamesFromPtrs = raw =>
    {
        var levelNames = new List<string>();
        for (int i = 0; i + 8 <= raw.Length; i += 8)
        {
            IntPtr lvl = (IntPtr)BitConverter.ToInt64(raw, i);
            if (lvl == IntPtr.Zero) continue;
            IntPtr outer = game.ReadPointer(lvl + 0x20);
            string lvlName = null;
            if (outer != IntPtr.Zero)
            {
                int nameIdx = game.ReadValue<int>(outer + 0x18);
                if (!levelNameCache.TryGetValue(nameIdx, out lvlName))
                {
                    lvlName = NameFromPool(namePool, nameIdx);
                    if (lvlName != null) levelNameCache[nameIdx] = lvlName;
                }
            }
            levelNames.Add(lvlName ?? "<unreadable>");
        }
        levelNames.Sort();
        return levelNames;
    };
    vars.NamesFromPtrs = NamesFromPtrs;

    vars.LastWorldPtr = IntPtr.Zero;
    vars.LevelsOffset = -1;
    vars.LastRaw = new byte[0];
    vars.LastLevels = new List<string>();
    vars.FindTimer = Stopwatch.StartNew();
    vars.LevelClock = Stopwatch.StartNew();  // for "areas stopped streaming" (relog guess)
    vars.LastLevelChangeMs = 0L;

    // ---- Unreal's list of every live object (GUObjectArray chunked array) ----
    // Found by shape in the module's writable sections:
    //   { Objects**, PreAllocated*, int MaxElements, int NumElements, int MaxChunks, int NumChunks }
    // and confirmed: object #0 is "/Script/CoreUObject" and the world object is at its own index.
    Func<IntPtr, int, IntPtr> ObjAt = (arrBase, objIndex) =>
    {
        IntPtr objsTable = game.ReadPointer(arrBase);
        if (objsTable == IntPtr.Zero) return IntPtr.Zero;
        IntPtr objChunk = game.ReadPointer(objsTable + (objIndex / 65536) * 8);
        if (objChunk == IntPtr.Zero) return IntPtr.Zero;
        return game.ReadPointer(objChunk + (objIndex % 65536) * 0x18);
    };

    IntPtr objArray = IntPtr.Zero;
    byte[] pe = game.ReadBytes(baseAddr, 0x1000);
    if (pe != null && namePool != IntPtr.Zero)
    {
        int ntOff = BitConverter.ToInt32(pe, 0x3C);
        int numSec = BitConverter.ToUInt16(pe, ntOff + 4 + 2);
        int optSize = BitConverter.ToUInt16(pe, ntOff + 4 + 16);
        int secTable = ntOff + 4 + 20 + optSize;
        IntPtr worldNow = gworld == IntPtr.Zero ? IntPtr.Zero : game.ReadPointer(gworld);
        int worldIdx = worldNow == IntPtr.Zero ? -1 : game.ReadValue<int>(worldNow + 0xC);
        for (int sIdx = 0; sIdx < numSec && objArray == IntPtr.Zero; sIdx++)
        {
            int so = secTable + sIdx * 40;
            uint secChars = BitConverter.ToUInt32(pe, so + 36);
            if ((secChars & 0x80000000u) == 0) continue; // writable sections only
            int vSize = BitConverter.ToInt32(pe, so + 8);
            int vAddr = BitConverter.ToInt32(pe, so + 12);
            for (int at = 0; at < vSize && objArray == IntPtr.Zero; at += 0x400000)
            {
                int readLen = Math.Min(0x400000 + 0x20, vSize - at);
                byte[] buf = game.ReadBytes(baseAddr + vAddr + at, readLen);
                if (buf == null) continue;
                for (int k = 0; k + 0x20 <= readLen; k += 8)
                {
                    int maxEl = BitConverter.ToInt32(buf, k + 0x10);
                    if (maxEl < 65536 || maxEl > 0x1000000) continue;
                    int numEl = BitConverter.ToInt32(buf, k + 0x14);
                    if (numEl < 1000 || numEl > maxEl) continue;
                    int maxCh = BitConverter.ToInt32(buf, k + 0x18);
                    if (maxCh != (maxEl + 65535) / 65536) continue;
                    int numCh = BitConverter.ToInt32(buf, k + 0x1C);
                    if (numCh < (numEl + 65535) / 65536 || numCh > maxCh) continue;
                    long tbl = BitConverter.ToInt64(buf, k);
                    if (tbl < 0x10000 || tbl > 0x7FFFFFFFFFFF) continue;
                    IntPtr cand = baseAddr + vAddr + at + k;
                    if (ObjName(ObjAt(cand, 0)) == "/Script/CoreUObject"
                        && (worldIdx < 0 || ObjAt(cand, worldIdx) == worldNow))
                    {
                        objArray = cand;
                        break;
                    }
                }
            }
        }
    }

    // Not ready yet (game still starting): fail init so LiveSplit retries it.
    if (namePool == IntPtr.Zero || gworld == IntPtr.Zero || objArray == IntPtr.Zero)
        throw new Exception("swjs: engine objects not found yet, retrying");
    // ---- Background scan (every ~1.5 s): boss meters and named cutscenes ----
    // holder[0] = long[] live UI_HUD_BossMeter_C widgets
    // holder[1] = long[] cutscene players; holder[2] = Dictionary<long,string> player -> cutscene name
    // holder[3] = long player controller; holder[4] = long UI_ROOT_C (root UI widget)
    // holder[5] = long[] live boss bars (UI_BossMeter_Bar_C)
    // holder[6] = long[] live skill-bought widgets (UI_SkillTree_AbilityAcquire_C)
    // holder[7] = long class object of UI_LocationStamp_C (area-name pop-up; learned by the scan)
    // holder[8] = bool: the fast pop-up watcher is armed (set by update, see vars.StampSplits)
    // holder[9] = int: new pop-ups the fast watcher has seen
    // holder[10] = object[] what the ticked splits need the scan to find (set by update):
    //   { HashSet<string> cutscene names, boss meters, boss bars, skill widgets, UI_ROOT_C, player controller, pop-ups, player state }
    // holder[11] = long player state (BP_SwPlayerState_C; owned upgrades, see vars.TagSplits)
    // holder[12] = long[] raptor AI controllers (AI_CON_Mount_Raptor_C). See vars.MountSplits.
    // holder[13] = bool: the timer is running (set by update). The scan pauses while it isn't.
    var holder = new object[] { new long[0], new long[0], new Dictionary<long, string>(), 0L, 0L, new long[0], new long[0], 0L, false, 0, null, 0L, new long[0], false };
    vars.Holder = holder;
    vars.ClassName = ClassName;
    vars.NameOf = (Func<int, string>)(nameIdx => NameFromPool(namePool, nameIdx));
    vars.TagNames = new Dictionary<int, string>();  // name index -> tag name (names never change)
    vars.TagPs = 0L;        // the player state the owned-upgrades list was last read from
    vars.TagRaw = null;     // that list as raw bytes (null = not read yet for this player state)
    vars.TagHave = new HashSet<string>();  // tag names in it
    vars.MenuCls = new Dictionary<long, string>();  // UI_ROOT_C screen -> its class name
    vars.CurMenu = 0L;      // the meditation menu currently/last open
    vars.CurMenuVis = -1;   // its +0x0C3 (00 visible, 01 collapsed)
    vars.LastSitBit = -1;   // PC+0x570 bit 0x10
    vars.CutLast = new Dictionary<long, byte>();
    vars.BossLast = new Dictionary<long, byte>();
    // Nekko rows parsed once: { offset, from byte, to byte }; last byte per AI controller, per row.
    var mountParsed = new List<int[]>();
    var mountLastRows = new List<Dictionary<long, byte>>();
    foreach (string[] mr in (string[][])vars.MountSplits)
    {
        mountParsed.Add(new int[] { Convert.ToInt32(mr[1], 16), int.Parse(mr[2]), int.Parse(mr[3]) });
        mountLastRows.Add(new Dictionary<long, byte>());
    }
    vars.MountParsed = mountParsed.ToArray();
    vars.MountLastRows = mountLastRows.ToArray();
    vars.MountTamed = 0L;                             // AI controller of this run's first tame (0 = none yet)
    vars.BarLast = new Dictionary<long, float>();   // boss bar -> last +0x338 value
    vars.SkillBase = new HashSet<long>();           // skill-bought widgets already alive when the menu opened
    vars.StampSeen = 0;                             // holder[9] as of the last tick
    vars.NeedTick = 0;                              // ticks until the scan's needs (holder[10]) are rebuilt
    var cts = new System.Threading.CancellationTokenSource();
    vars.Cts = cts;
    if (objArray != IntPtr.Zero)
    {
        IntPtr objArrayCopy = objArray;
        System.Threading.Tasks.Task.Factory.StartNew(() =>
        {
            var classLooked = new Dictionary<int, bool>();   // class name index -> is it a class we look for
            var classNameIdx = new Dictionary<long, int>();  // class object -> its name index
            string[] needles = { "bossmeter", "levelsequenceactor", "levelsequenceplayer", "playercontroller", "ui_root_c", "abilityacquire", "locationstamp", "swplayerstate", "mount_raptor" };
            // Only NEW objects are read: the object table has ~360k entries, and reading every
            // object's header each pass costs one memory read per object. Each slot's object
            // pointer from the last pass is kept (8 bytes a slot, ~3 MB); a slot with the same
            // pointer still holds the same object. Only objects of a class we look for are
            // remembered (a few thousand). Every 20th pass (~30 s) re-reads everything, in case
            // the game reused a slot and an address for a different object.
            var slotPtr = new Dictionary<int, long[]>();     // chunk -> each slot's object pointer last pass
            var known = new Dictionary<long, long[]>();      // object of a looked-for class -> { class object, class name index, name index }
            var nameCache = new Dictionary<int, string>();   // name index -> name (names never change)
            var actorOff = new Dictionary<long, int>();      // cutscene actor -> offset of its player pointer
            int pass = 0;
            Func<int, string> CachedName = idx =>
            {
                string s;
                if (nameCache.TryGetValue(idx, out s)) return s;
                s = NameFromPool(namePool, idx) ?? "";
                if (s != "") nameCache[idx] = s;
                return s;
            };
            // Is this class one we look for? Reads only the names of classes we come across
            // (once each), not the game's whole name table.
            Func<int, bool> IsLookedFor = cls =>
            {
                bool yes;
                if (classLooked.TryGetValue(cls, out yes)) return yes;
                if (cls < 0) return false;
                string cn = CachedName(cls);
                if (cn == "") return false;   // unreadable right now: try again next time
                string low = cn.ToLowerInvariant();
                yes = needles.Any(nd => low.Contains(nd));
                classLooked[cls] = yes;
                return yes;
            };
            while (!cts.IsCancellationRequested)
            {
                try
                {
                    // What the ticked splits need (holder[10], set by update). Nothing yet = wait.
                    object[] need = holder[10] as object[];
                    if (need == null) { cts.Token.WaitHandle.WaitOne(200); continue; }
                    // Timer not running: pause (splits only fire while it runs). The first pass
                    // still runs, so the cache is warm and the timer's start isn't held up by a
                    // full read of every object. Checked every 200 ms, so it resumes quickly.
                    if (!(bool)holder[13] && pass > 0) { cts.Token.WaitHandle.WaitOne(200); continue; }
                    var needCuts = (HashSet<string>)need[0];
                    bool needMeters = (bool)need[1], needBars = (bool)need[2], needSkills = (bool)need[3];
                    bool needRoot = (bool)need[4], needPc = (bool)need[5], needStamp = (bool)need[6], needPs = (bool)need[7];
                    bool needMount = (bool)need[8];
                    if (needCuts.Count == 0 && !needMeters && !needBars && !needSkills && !needRoot && !needPc && !needStamp && !needPs && !needMount)
                    {
                        // Nothing to look for: drop the cache and what we found.
                        slotPtr.Clear(); known.Clear(); actorOff.Clear();
                        holder[2] = new Dictionary<long, string>(); holder[1] = new long[0]; holder[0] = new long[0];
                        holder[3] = 0L; holder[4] = 0L; holder[5] = new long[0]; holder[6] = new long[0]; holder[11] = 0L;
                        holder[12] = new long[0];
                        cts.Token.WaitHandle.WaitOne(1500);
                        continue;
                    }
                    bool fullPass = ++pass % 20 == 0;
                    // Walk the object table; read only objects that are new since the last pass.
                    int num = game.ReadValue<int>(objArrayCopy + 0x14);
                    IntPtr tblPtr = game.ReadPointer(objArrayCopy);
                    var meters = new List<long>();
                    var mountAis = new List<long>();
                    var bars = new List<long>();
                    var skillBought = new List<long>();
                    long pcFound = 0;
                    long rootFound = 0;
                    long psFound = 0;
                    var seqActors = new List<KeyValuePair<long, string>>();
                    var seqPlayers = new HashSet<long>();
                    var newKnown = new Dictionary<long, long[]>();
                    for (int c = 0; c * 65536 < num; c++)
                    {
                        int inChunk = Math.Min(65536, num - c * 65536);
                        byte[] items = game.ReadBytes(game.ReadPointer(tblPtr + c * 8), inChunk * 0x18);
                        if (items == null) continue;
                        long[] ptrs;
                        if (!slotPtr.TryGetValue(c, out ptrs)) { ptrs = new long[65536]; slotPtr[c] = ptrs; }
                        for (int j = 0; j < inChunk; j++)
                        {
                            long o = BitConverter.ToInt64(items, j * 0x18);
                            long[] info;
                            if (o == 0) { ptrs[j] = 0; continue; }
                            if (!fullPass && o == ptrs[j])
                            {
                                // Same object as last pass: only those of a looked-for class matter.
                                if (!known.TryGetValue(o, out info)) continue;
                            }
                            else
                            {
                                byte[] head = game.ReadBytes((IntPtr)o, 0x20);
                                if (head == null) { ptrs[j] = 0; continue; }
                                ptrs[j] = o;
                                long clsNew = BitConverter.ToInt64(head, 0x10);
                                int cIdxNew;
                                if (!classNameIdx.TryGetValue(clsNew, out cIdxNew))
                                {
                                    cIdxNew = clsNew == 0 ? -1 : game.ReadValue<int>((IntPtr)(clsNew + 0x18));
                                    classNameIdx[clsNew] = cIdxNew;
                                }
                                if (!IsLookedFor(cIdxNew)) continue;
                                info = new long[] { clsNew, cIdxNew, BitConverter.ToInt32(head, 0x18) };
                            }
                            newKnown[o] = info;
                            long clsObj = info[0];
                            string cName = CachedName((int)info[1]);
                            string oName = CachedName((int)info[2]);
                            // The pop-up's class object, learned from any object of that class (its
                            // Default__ template exists from startup), for the fast pop-up watcher.
                            if (cName == "UI_LocationStamp_C") holder[7] = clsObj;
                            if (oName.StartsWith("Default__")) continue;
                            // Keep only what the ticked splits need.
                            if (cName == "UI_HUD_BossMeter_C") { if (needMeters && meters.Count < 4) meters.Add(o); }
                            else if (cName == "AI_CON_Mount_Raptor_C") { if (needMount && mountAis.Count < 64) mountAis.Add(o); }  // up to 24 alive at once seen (2026-11-23)
                            else if (cName == "UI_BossMeter_Bar_C") { if (needBars && bars.Count < 8) bars.Add(o); }
                            else if (cName == "UI_SkillTree_AbilityAcquire_C") { if (needSkills && skillBought.Count < 64) skillBought.Add(o); }
                            else if (cName == "LevelSequencePlayer") { if (needCuts.Count > 0) seqPlayers.Add(o); }
                            else if (cName.Contains("LevelSequenceActor")) { if (needCuts.Contains(oName)) seqActors.Add(new KeyValuePair<long, string>(o, oName)); }
                            else if (cName == "UI_ROOT_C") { if (needRoot && rootFound == 0) rootFound = o; }
                            else if (cName.ToLowerInvariant().Contains("playercontroller")) { if (needPc && pcFound == 0) pcFound = o; }
                            else if (cName == "BP_SwPlayerState_C") { if (needPs && psFound == 0) psFound = o; }
                        }
                    }
                    known = newKnown;

                    // 3. Pair each named cutscene actor with its LevelSequencePlayer (a pointer
                    //    inside the actor's first 0x800 bytes; +0x270 in this build). The offset
                    //    found last pass is checked first with one small read.
                    var players = new List<long>();
                    var cutNamesMap = new Dictionary<long, string>();
                    var newActorOff = new Dictionary<long, int>();
                    foreach (var act in seqActors)
                    {
                        if (players.Count >= 200) break;
                        int knownOff;
                        if (actorOff.TryGetValue(act.Key, out knownOff))
                        {
                            long cachedPlayer = game.ReadValue<long>((IntPtr)(act.Key + knownOff));
                            if (seqPlayers.Contains(cachedPlayer))
                            {
                                players.Add(cachedPlayer);
                                cutNamesMap[cachedPlayer] = act.Value;
                                newActorOff[act.Key] = knownOff;
                                continue;
                            }
                        }
                        byte[] actBytes = game.ReadBytes((IntPtr)act.Key, 0x800);
                        if (actBytes == null) continue;
                        for (int ao = 0; ao + 8 <= actBytes.Length; ao += 8)
                        {
                            long maybePlayer = BitConverter.ToInt64(actBytes, ao);
                            if (seqPlayers.Contains(maybePlayer))
                            {
                                players.Add(maybePlayer);
                                cutNamesMap[maybePlayer] = act.Value;
                                newActorOff[act.Key] = ao;
                                break;
                            }
                        }
                    }
                    actorOff = newActorOff;
                    holder[2] = cutNamesMap;
                    holder[1] = players.ToArray();
                    holder[0] = meters.ToArray();
                    holder[3] = pcFound;
                    holder[4] = rootFound;
                    holder[5] = bars.ToArray();
                    holder[6] = skillBought.ToArray();
                    holder[11] = psFound;
                    holder[12] = mountAis.ToArray();
                }
                catch { }
                cts.Token.WaitHandle.WaitOne(1500);
            }
        }, cts.Token, System.Threading.Tasks.TaskCreationOptions.LongRunning, System.Threading.Tasks.TaskScheduler.Default);

        // ---- Fast pop-up watcher (every ~100 ms, only while armed: see vars.StampSplits) ----
        // Reads the object table's slot pointers in bulk and checks only slots whose pointer
        // changed since the last pass (= new objects) against the pop-up's class object.
        System.Threading.Tasks.Task.Factory.StartNew(() =>
        {
            var lastChunks = new Dictionary<int, byte[]>();
            while (!cts.IsCancellationRequested)
            {
                try
                {
                    long stampCls = (long)holder[7];
                    if (!(bool)holder[8] || stampCls == 0) lastChunks.Clear();
                    else
                    {
                        bool firstPass = lastChunks.Count == 0;
                        int numF = game.ReadValue<int>(objArrayCopy + 0x14);
                        IntPtr tblF = game.ReadPointer(objArrayCopy);
                        for (int cf = 0; cf * 65536 < numF; cf++)
                        {
                            int inChunkF = Math.Min(65536, numF - cf * 65536);
                            byte[] itemsF = game.ReadBytes(game.ReadPointer(tblF + cf * 8), inChunkF * 0x18);
                            if (itemsF == null) continue;
                            byte[] prevF;
                            bool hasPrev = lastChunks.TryGetValue(cf, out prevF);
                            if (!firstPass)
                            {
                                int prevN = hasPrev ? prevF.Length / 0x18 : 0;
                                for (int jf = 0; jf < inChunkF; jf++)
                                {
                                    long oF = BitConverter.ToInt64(itemsF, jf * 0x18);
                                    if (oF == 0) continue;
                                    if (jf < prevN && oF == BitConverter.ToInt64(prevF, jf * 0x18)) continue;
                                    if (game.ReadValue<long>((IntPtr)(oF + 0x10)) == stampCls)
                                        holder[9] = (int)holder[9] + 1;
                                }
                            }
                            lastChunks[cf] = itemsF;
                        }
                    }
                }
                catch { }
                cts.Token.WaitHandle.WaitOne(100);
            }
        }, cts.Token, System.Threading.Tasks.TaskCreationOptions.LongRunning, System.Threading.Tasks.TaskScheduler.Default);
    }
}

update
{
    // Set on the tick a start/split condition is met; cleared every tick so it can't go stale.
    vars.StartNow = false;
    vars.SplitNow = false;

    // New run (timer started) or reset: every split point is available again.
    TimerPhase phase = timer.CurrentPhase;
    if (phase != (TimerPhase)vars.LastPhase)
    {
        if (phase == TimerPhase.NotRunning
            || ((TimerPhase)vars.LastPhase == TimerPhase.NotRunning && phase == TimerPhase.Running))
        {
            ((HashSet<string>)vars.Done).Clear();
            ((Dictionary<string, int>)vars.CutStops).Clear();
            ((HashSet<string>)vars.CutSeen).Clear();
            ((Dictionary<string, int>)vars.PlanetExits).Clear();
            vars.MountTamed = 0L;
        }
        vars.LastPhase = phase;
    }

    if (vars.GWorld == IntPtr.Zero || vars.Pool == IntPtr.Zero) return false;

    object[] hold = vars.Holder;
    HashSet<string> done = vars.Done;
    HashSet<string> cutSeen = vars.CutSeen;
    bool running = phase == TimerPhase.Running;
    List<string> curLevels = vars.LastLevels;

    // Is this split point ticked under any ticked route?
    Dictionary<string, List<string>> routeIds = vars.RouteIds;
    Func<string, bool> Enabled = pointKey =>
    {
        List<string> sids;
        if (!routeIds.TryGetValue(pointKey, out sids)) return false;
        foreach (string sid in sids) if (settings[sid]) return true;
        return false;
    };

    // What the background scan should look for: only what the ticked splits use. Rebuilt about
    // once a second, since settings can change while LiveSplit is open.
    if ((int)vars.NeedTick <= 0)
    {
        vars.NeedTick = 60;
        var nCuts = new HashSet<string>();
        bool nMeters = false, nBars = false, nSkills = false, nRoot = false, nPc = false, nStamp = false, nPs = false, nMount = false;
        foreach (string[] row in (string[][])vars.CutSplits)
            if (Enabled(row[0])) foreach (string cn in row[1].Split('|')) nCuts.Add(cn);
        foreach (string[] row in (string[][])vars.BossSplits)
            if (Enabled(row[0])) { nMeters = true; if (row[2] != "") nCuts.Add(row[2]); }
        foreach (string[] row in (string[][])vars.HealthSplits)
            if (Enabled(row[0])) { nBars = true; nCuts.Add(row[2]); }
        foreach (string[] row in (string[][])vars.DeathSplits)
            if (Enabled(row[0])) nCuts.Add(row[2]);
        foreach (string[] row in (string[][])vars.SkillSplits)
            if (Enabled(row[0])) { nSkills = true; nRoot = true; }
        foreach (string[] row in (string[][])vars.StampSplits)
            if (Enabled(row[0])) nStamp = true;
        foreach (string[] row in (string[][])vars.TagSplits)
            if (Enabled(row[0])) nPs = true;
        // Nekko Tame: track the Relter taming outro; look for Nekkos only once it stopped this
        // run, and only until every ticked Nekko Tame split has fired (developer, 2026-12-02).
        foreach (string[] row in (string[][])vars.MountSplits)
            if (Enabled(row[0]))
            {
                nCuts.Add("COW_BeastTameOutro_Master");
                if (cutSeen.Contains("stop:COW_BeastTameOutro_Master") && !done.Contains(row[0])) nMount = true;
            }
        // Meditation: SIT = player controller flag; LEAVE = the menu (in UI_ROOT_C's screens).
        foreach (string[] row in (string[][])vars.MedSplits)
            if (Enabled(row[0])) { if (settings["opt_med_leave"]) nRoot = true; else nPc = true; }
        // Fast-travel splits use the menu; Nekko Warp (after Tanalorr) also needs the Tanalorr cutscene.
        if (Enabled("kob_kobolorr_start") || Enabled("kob_nekko_warp2")) nRoot = true;
        if (Enabled("kob_nekko_warp2")) nCuts.Add("COW_AllAboutThatZee_Master");
        // Relog-finished splits use the player controller.
        if (settings["opt_quit_relog"] && (Enabled("kob_kobolorr_end") || Enabled("kob_rehab_tower_quitout"))) nPc = true;
        // All planet travels: leaving Coruscant = the takeoff cutscene.
        if (settings["opt_all_travels"]) nCuts.Add("COR_Takeoff_Master");
        hold[10] = new object[] { nCuts, nMeters, nBars, nSkills, nRoot, nPc, nStamp, nPs, nMount };

        // Forget objects the scan no longer finds, so these tables don't grow all session and a
        // new object at a reused address starts fresh (its first read only records the value).
        var liveCuts = new HashSet<long>((long[])hold[1]);
        var liveMeters = new HashSet<long>((long[])hold[0]);
        var liveBars = new HashSet<long>((long[])hold[5]);
        var liveAis = new HashSet<long>((long[])hold[12]);
        Dictionary<long, byte> pruneCut = vars.CutLast, pruneBoss = vars.BossLast;
        Dictionary<long, float> pruneBar = vars.BarLast;
        foreach (long k in pruneCut.Keys.Where(k => !liveCuts.Contains(k)).ToList()) pruneCut.Remove(k);
        foreach (long k in pruneBoss.Keys.Where(k => !liveMeters.Contains(k)).ToList()) pruneBoss.Remove(k);
        foreach (long k in pruneBar.Keys.Where(k => !liveBars.Contains(k)).ToList()) pruneBar.Remove(k);
        foreach (Dictionary<long, byte> pruneMount in (Dictionary<long, byte>[])vars.MountLastRows)
            foreach (long k in pruneMount.Keys.Where(k => !liveAis.Contains(k)).ToList()) pruneMount.Remove(k);
    }
    vars.NeedTick = (int)vars.NeedTick - 1;
    // The background scan only runs while the timer runs (release script only; see init).
    hold[13] = running;

    // BOSS KILLS (vars.BossSplits): the live boss meter's state byte at +0x188 goes 1 -> 2 when
    // the bar starts draining at the killing blow.
    Dictionary<long, byte> bossLast = vars.BossLast;
    foreach (long meterObj in (long[])hold[0])
    {
        byte[] mb = game.ReadBytes((IntPtr)(meterObj + 0x188), 1);
        if (mb == null) continue;
        byte prevMeter;
        if (!bossLast.TryGetValue(meterObj, out prevMeter)) { bossLast[meterObj] = mb[0]; continue; }
        if (mb[0] == prevMeter) continue;
        bossLast[meterObj] = mb[0];
        if (prevMeter != 1 || mb[0] != 2 || !running) continue;
        foreach (string[] bs in (string[][])vars.BossSplits)
        {
            if (!curLevels.Contains(bs[1])) continue;
            if (bs[2] != "" && !cutSeen.Contains("start:" + bs[2])) continue;
            if (!Enabled(bs[0]) || done.Contains(bs[0])) continue;
            done.Add(bs[0]);
            vars.SplitNow = true;
        }
    }

    // NEKKO TAME (vars.MountSplits): a byte on a Nekko's AI controller changes. The first read
    // of each controller only records its value. Only Nekkos after the Relter tame count
    // (developer, 2026-12-02: you pass many Nekkos before you can tame one): nothing is read
    // until the Relter taming outro has stopped this run. Then the first start-byte flip picks
    // the tamed Nekko, and only that controller's bytes fire. Once every ticked Nekko Tame
    // split has fired, nothing is read again this run (developer, 2026-12-02).
    string[][] mountRows = vars.MountSplits;
    int[][] mountP = vars.MountParsed;
    Dictionary<long, byte>[] mountLastRows = vars.MountLastRows;
    if (cutSeen.Contains("stop:COW_BeastTameOutro_Master")
        && mountRows.Any(mr => Enabled(mr[0]) && !done.Contains(mr[0])))
    {
        foreach (long aiObj in (long[])hold[12])
        {
            for (int mi = 0; mi < mountRows.Length; mi++)
            {
                byte[] mbt = game.ReadBytes((IntPtr)(aiObj + mountP[mi][0]), 1);
                if (mbt == null) continue;
                Dictionary<long, byte> mountLast = mountLastRows[mi];
                byte mprev;
                bool mseen = mountLast.TryGetValue(aiObj, out mprev);
                mountLast[aiObj] = mbt[0];
                if (!mseen || mprev == mbt[0] || !running) continue;
                if (mprev != mountP[mi][1] || mbt[0] != mountP[mi][2]) continue;
                if (!curLevels.Contains("COW_World")) continue;
                if ((long)vars.MountTamed == 0L && mi == 0) vars.MountTamed = aiObj;
                if ((long)vars.MountTamed != aiObj) continue;
                if (!Enabled(mountRows[mi][0]) || done.Contains(mountRows[mi][0])) continue;
                done.Add(mountRows[mi][0]);
                vars.SplitNow = true;
            }
        }
    }

    // Cutscenes: each named cutscene's LevelSequencePlayer has a playing flag at +0x570.
    Dictionary<long, string> cutNames = (Dictionary<long, string>)hold[2];
    Dictionary<long, byte> cutLast = vars.CutLast;
    foreach (long seqObj in (long[])hold[1])
    {
        byte[] cb = game.ReadBytes((IntPtr)(seqObj + 0x570), 1);
        if (cb == null) continue;
        byte playing = cb[0];
        byte prevPlaying;
        if (!cutLast.TryGetValue(seqObj, out prevPlaying)) { cutLast[seqObj] = playing; continue; }
        if (playing == prevPlaying) continue;
        cutLast[seqObj] = playing;
        string edge = (prevPlaying == 0 && playing == 1) ? "start"
                    : (prevPlaying == 1 && playing == 0) ? "stop" : "";
        if (edge == "" || !running) continue;
        string cutName;
        if (!cutNames.TryGetValue(seqObj, out cutName)) continue;
        cutSeen.Add(edge + ":" + cutName);
        // Count stops per cutscene this run: a skipped cutscene stops (skip), replays its
        // last ~4 s, and stops again (end). "stop2" = that second stop.
        Dictionary<string, int> cutStops = vars.CutStops;
        int stopsSoFar = 0;
        if (edge == "stop")
        {
            cutStops.TryGetValue(cutName, out stopsSoFar);
            stopsSoFar++;
            cutStops[cutName] = stopsSoFar;
        }
        foreach (string[] cs in (string[][])vars.CutSplits)
        {
            bool edgeOk = cs[2] == edge || (cs[2] == "stop2" && edge == "stop" && stopsSoFar == 2);
            if (!edgeOk || done.Contains(cs[0]) || !Enabled(cs[0])) continue;
            if (!cs[1].Split('|').Contains(cutName)) continue;
            done.Add(cs[0]);
            vars.SplitNow = true;
        }
        // ALL PLANET TRAVELS (Options): leaving Coruscant = the takeoff cutscene's first stop
        // (skipped or ended), not the hyperspace load.
        if (settings["opt_all_travels"] && cutName == "COR_Takeoff_Master" && edge == "stop" && stopsSoFar == 1)
            vars.SplitNow = true;
    }

    // Meditation points. SIT = player controller +0x570 bit 0x10 turns off.
    // LEAVE = the meditation menu (UI_SavePoint_PreVoid_C, found in UI_ROOT_C's list of open
    // screens at +0x2B0) goes from visible to collapsed (+0x0C3: 00 -> 01) on pressing exit.
    string medEvent = "";
    bool relogDone = false;
    // Fire a split once per run (if ticked and the timer is running).
    Action<string> Fire = key =>
    {
        if (running && Enabled(key) && !done.Contains(key))
        {
            done.Add(key);
            vars.SplitNow = true;
        }
    };
    // HEALTH-BAR SPLITS (vars.HealthSplits, GUESS): the boss bar's +0x338 float crosses the
    // threshold (from above to at/below it).
    Dictionary<long, float> barLast = vars.BarLast;
    foreach (long barObj in (long[])hold[5])
    {
        byte[] hb = game.ReadBytes((IntPtr)(barObj + 0x338), 4);
        if (hb == null) continue;
        float hp = BitConverter.ToSingle(hb, 0);
        float prevHp;
        if (!barLast.TryGetValue(barObj, out prevHp)) { barLast[barObj] = hp; continue; }
        if (hp == prevHp) continue;
        barLast[barObj] = hp;
        foreach (string[] hs in (string[][])vars.HealthSplits)
        {
            float thr = float.Parse(hs[3], System.Globalization.CultureInfo.InvariantCulture);
            if (prevHp > thr && hp <= thr + 0.0001f && hp >= 0f
                && curLevels.Contains(hs[1]) && cutSeen.Contains("start:" + hs[2]))
                Fire(hs[0]);
        }
    }

    // AREA-NAME POP-UP SPLITS (vars.StampSplits, GUESS): while a rule's levels match, arm the
    // fast watcher (holder[8]); a new pop-up it sees (holder[9] went up) fires the split.
    bool armStamp = false;
    int stampsNow = (int)hold[9];
    foreach (string[] st in (string[][])vars.StampSplits)
    {
        if (!running || !Enabled(st[0]) || done.Contains(st[0])) continue;
        if (!st[1].Split('|').All(lv => curLevels.Contains(lv))) continue;
        if (st[2].Split('|').Any(lv => curLevels.Contains(lv))) continue;
        armStamp = true;
        if (stampsNow > (int)vars.StampSeen) Fire(st[0]);
    }
    vars.StampSeen = stampsNow;
    hold[8] = armStamp;

    // ABILITY-UNLOCK SPLITS (vars.TagSplits, GUESS): a tag is new in the player state's owned
    // upgrades list. One small read a tick; the names are read only when the list changes.
    long psObj = (long)hold[11];
    if (psObj != (long)vars.TagPs) { vars.TagPs = psObj; vars.TagRaw = null; }
    if (psObj != 0)
    {
        byte[] tagHdr = game.ReadBytes((IntPtr)(psObj + 0x3B0), 12);
        if (tagHdr != null)
        {
            long tagArr = BitConverter.ToInt64(tagHdr, 0);
            int tagNum = BitConverter.ToInt32(tagHdr, 8);
            byte[] tagRaw = (tagArr != 0 && tagNum >= 0 && tagNum <= 512)
                ? (tagNum == 0 ? new byte[0] : game.ReadBytes((IntPtr)tagArr, tagNum * 8)) : null;
            byte[] tagPrev = vars.TagRaw;
            if (tagRaw != null && (tagPrev == null || !tagRaw.SequenceEqual(tagPrev)))
            {
                Dictionary<int, string> tagNames = vars.TagNames;
                var tagNow = new HashSet<string>();
                for (int ti = 0; ti + 8 <= tagRaw.Length; ti += 8)
                {
                    int tIdx = BitConverter.ToInt32(tagRaw, ti);
                    string tName;
                    if (!tagNames.TryGetValue(tIdx, out tName))
                    {
                        tName = vars.NameOf(tIdx) ?? "";
                        if (tName != "") tagNames[tIdx] = tName;
                    }
                    if (tName != "") tagNow.Add(tName);
                }
                HashSet<string> tagHave = vars.TagHave;
                if (tagPrev != null)
                    foreach (string[] tg in (string[][])vars.TagSplits)
                        if (tagNow.Contains(tg[1]) && !tagHave.Contains(tg[1]) && curLevels.Contains(tg[2]))
                            Fire(tg[0]);
                vars.TagHave = tagNow;
                vars.TagRaw = tagRaw;
            }
        }
    }

    long pcObj = (long)hold[3];
    if (pcObj != 0)
    {
        // PC+0x560 = a counter (input/UI layers?), PC+0x570 bit 0x10 = sit flag.
        byte[] sb = game.ReadBytes((IntPtr)(pcObj + 0x560), 0x11);
        if (sb != null)
        {
            int sitBit = sb[0x10] & 0x10;
            if ((int)vars.LastSitBit == 0x10 && sitBit == 0) medEvent = "sit";
            vars.LastSitBit = sitBit;
            // RELOG FINISHED (GUESS): after a relog starts loading, the first drop of PC+0x560.
            int v560 = sb[0];
            if ((int)vars.RelogState == 2 && (int)vars.Rel560 >= 0 && v560 < (int)vars.Rel560 && (((Stopwatch)vars.LevelClock).ElapsedMilliseconds - (long)vars.LastLevelChangeMs) >= 1000) relogDone = true;
            vars.Rel560 = v560;
        }
    }
    long rootObj = (long)hold[4];
    if (rootObj != 0)
    {
        byte[] arrHdr = game.ReadBytes((IntPtr)(rootObj + 0x2B0), 16);
        if (arrHdr != null)
        {
            long arrPtr = BitConverter.ToInt64(arrHdr, 0);
            int arrNum = BitConverter.ToInt32(arrHdr, 8);
            if (arrPtr != 0 && arrNum > 0 && arrNum <= 32)
            {
                byte[] elems = game.ReadBytes((IntPtr)arrPtr, arrNum * 8);
                Dictionary<long, string> menuCls = vars.MenuCls;
                if (elems != null)
                {
                    for (int ei = 0; ei < arrNum; ei++)
                    {
                        long el = BitConverter.ToInt64(elems, ei * 8);
                        if (el == 0) continue;
                        string ecn;
                        if (!menuCls.TryGetValue(el, out ecn))
                        {
                            ecn = vars.ClassName((IntPtr)el) ?? "";
                            menuCls[el] = ecn;
                        }
                        if (ecn == "UI_SavePoint_PreVoid_C" && el != (long)vars.CurMenu)
                        {
                            vars.CurMenu = el;
                            vars.CurMenuVis = -1;
                            vars.SkillBase = new HashSet<long>((long[])hold[6]);
                        }
                    }
                }
            }
        }
    }
    // The menu is only read while a ticked split needs it (UI_ROOT_C found = needed).
    long curMenu = rootObj != 0 ? (long)vars.CurMenu : 0L;
    bool fastTravel = false;
    if (curMenu != 0)
    {
        byte[] vb = game.ReadBytes((IntPtr)(curMenu + 0xC3), 1);
        if (vb != null)
        {
            int vis = vb[0];
            if ((int)vars.CurMenuVis == 0 && vis == 1 && medEvent == "") medEvent = "leave";
            // FAST TRAVEL (GUESS): the menu closes straight from the map (02 hidden -> 01).
            if ((int)vars.CurMenuVis == 2 && vis == 1) fastTravel = true;
            // SKILLS (confirmed live 2026-12-02): the menu closes after a skill was bought while it was open.
            if (((int)vars.CurMenuVis == 0 || (int)vars.CurMenuVis == 2) && vis == 1)
            {
                HashSet<long> skillBase = vars.SkillBase;
                if (((long[])hold[6]).Any(sk => !skillBase.Contains(sk)))
                    foreach (string[] ss in (string[][])vars.SkillSplits)
                        if (ss[1] == "" || curLevels.Contains(ss[1])) Fire(ss[0]);
            }
            vars.CurMenuVis = vis;
        }
    }
    if (medEvent != "" && running && medEvent == (settings["opt_med_leave"] ? "leave" : "sit"))
    {
        foreach (string[] ms in (string[][])vars.MedSplits)
        {
            if (done.Contains(ms[0]) || !Enabled(ms[0])) continue;
            if (!ms[1].Split('|').All(lv => curLevels.Contains(lv))) continue;
            done.Add(ms[0]);
            vars.SplitNow = true;
        }
    }
    // KOBOLORR START (GUESS): fast travel confirmed while Koboh AND Tanalorr are both loaded.
    if (fastTravel && curLevels.Contains("COW_World") && curLevels.Contains("TAN_World"))
        Fire("kob_kobolorr_start");
    // NEKKO WARP, after Tanalorr (confirmed live 2026-12-02, targeted test): the first fast travel confirmed from the map on Koboh
    // (not Kobolorr) after the Tanalorr unlock cutscene stopped this run. 1 press, -1.25 s
    // (2026-11-24). Not the retired kob_nekko_warp (after Dagan 3).
    if (fastTravel && curLevels.Contains("COW_World") && !curLevels.Contains("TAN_World")
        && cutSeen.Contains("stop:COW_AllAboutThatZee_Master"))
        Fire("kob_nekko_warp2");
    // RELOG FINISHED (GUESS), for the place the last tracked quit-out happened.
    if (relogDone)
    {
        if (settings["opt_quit_relog"]) Fire(((string)vars.RelogKind) == "kobolorr" ? "kob_kobolorr_end" : "kob_rehab_tower_quitout");
        vars.RelogState = 0;
    }

    // Loaded levels (streaming areas): needed for the start and the area-based splits.
    IntPtr curWorld = game.ReadPointer((IntPtr)vars.GWorld);
    if (curWorld != (IntPtr)vars.LastWorldPtr)
    {
        vars.LastWorldPtr = curWorld;
        vars.LevelsOffset = -1;
        vars.LastRaw = new byte[0];
        vars.LastLevels = new List<string>();
    }
    if (curWorld == IntPtr.Zero) return vars.SplitNow;
    if (vars.LevelsOffset < 0)
    {
        if (vars.FindTimer.ElapsedMilliseconds < 500) return vars.SplitNow;
        vars.FindTimer.Restart();
        int found = vars.FindLevelsArray(curWorld);
        if (found < 0) return vars.SplitNow;
        vars.LevelsOffset = found;
    }

    // (Early exits return vars.SplitNow: returning false would skip the split block.)
    byte[] nowRaw = vars.ReadLevelPtrs(curWorld, (int)vars.LevelsOffset);
    if (nowRaw.SequenceEqual((byte[])vars.LastRaw)) return vars.SplitNow;
    vars.LastRaw = nowRaw;
    vars.LastLevelChangeMs = ((Stopwatch)vars.LevelClock).ElapsedMilliseconds;

    List<string> nowLevels = vars.NamesFromPtrs(nowRaw);
    List<string> prevLevels = vars.LastLevels;
    var added = nowLevels.Except(prevLevels).ToList();
    var removed = prevLevels.Except(nowLevels).ToList();
    vars.LastLevels = nowLevels;

    // START: control gained after the intro = the intro's cinematic level unloads while
    // Coruscant is loaded with its post-intro (visit 1b) lighting, off the title screen.
    if (removed.Contains("CIN_COR_DarkTimes")
        && nowLevels.Contains("CORU_World")
        && nowLevels.Contains("CORU_Global_Visit1b_lgt")
        && !nowLevels.Contains("TTL_World"))
        vars.StartNow = true;

    // AREA-BASED SPLITS (vars.LevelSplits), only while the row's planet world is still loaded.
    if (running)
    {
        foreach (string[] ls in (string[][])vars.LevelSplits)
        {
            if (done.Contains(ls[0]) || !Enabled(ls[0]) || !nowLevels.Contains(ls[3])) continue;
            if (ls.Length > 4 && ls[4].Split('|').Any(lv => nowLevels.Contains(lv))) continue;
            bool hit = ls[2] == "load" ? added.Contains(ls[1]) : removed.Contains(ls[1]);
            if (!hit) continue;
            done.Add(ls[0]);
            vars.SplitNow = true;
        }
    }

    // DEATH WARPS (vars.DeathSplits, GUESS): a planet world unloads, then loads back with no
    // title screen (quit-out) or hyperspace (travel) in between.
    HashSet<string> worldGone = vars.WorldGone;
    foreach (string pwGone in removed)
        if (pwGone.EndsWith("_World") && pwGone != "TTL_World" && pwGone != "HYP_World") worldGone.Add(pwGone);
    if (nowLevels.Contains("TTL_World") || nowLevels.Contains("HYP_World")) worldGone.Clear();
    foreach (string pwBack in added)
    {
        if (!worldGone.Remove(pwBack)) continue;
        foreach (string[] ds in (string[][])vars.DeathSplits)
            if (ds[1] == pwBack && cutSeen.Contains("stop:" + ds[2])) Fire(ds[0]);
    }

    // LEAVING A PLANET (vars.ExitSplits, GUESS): hyperspace loads; the planet being left is the
    // planet world that was loaded the tick before. Counted per planet, per run.
    if (running && added.Contains("HYP_World"))
    {
        Dictionary<string, int> planetExits = vars.PlanetExits;
        foreach (string pwLeft in prevLevels)
        {
            if (!pwLeft.EndsWith("_World") || pwLeft == "TTL_World" || pwLeft == "HYP_World") continue;
            int exitCount;
            planetExits.TryGetValue(pwLeft, out exitCount);
            exitCount++;
            planetExits[pwLeft] = exitCount;
            foreach (string[] xs in (string[][])vars.ExitSplits)
                if (xs[1] == pwLeft && xs[2] == exitCount.ToString()) Fire(xs[0]);
            // ALL PLANET TRAVELS (Options, GUESS): every exit splits, not once per run. Leaving
            // Coruscant is left out here: its takeoff cutscene skip is used instead (above).
            if (settings["opt_all_travels"] && pwLeft != "CORU_World") vars.SplitNow = true;
        }
    }

    // KOOB: the loading trigger. FOR300_Col unloads while the observatory power-on
    // cinematic level is loaded (closest change to the runner's on-time press, -0.07 s), and
    // FOR200_Col loaded in the last 1.5 s (it loads ~0.7 s before on a real KOOB; without it,
    // flying off after Relter fired a false KOOB).
    if (added.Contains("FOR200_Col")) vars.For200AddedAt = DateTime.Now;
    if (removed.Contains("FOR300_Col") && nowLevels.Contains("CIN_COW_observatoryPowerOn")
        && (DateTime.Now - (DateTime)vars.For200AddedAt).TotalSeconds <= 1.5)
        Fire("kob_koob");

    // QUIT-OUTS (confirmed live in quit mode: Kobolorr End 2026-11-18, Rehab Tower 2026-11-30): Koboh starts unloading (not for a title-screen load). Which one by
    // what was loaded the tick before: both planets = Kobolorr; Rehab Tower's areas = Rehab.
    // A quit-out often loads the title-screen world a tick or two before Koboh unloads, so a
    // title world that loaded in the last 0.5 s still counts as a quit-out.
    if (added.Contains("TTL_World")) vars.TtlAddedAt = DateTime.Now;
    if (removed.Contains("COW_World") && (!nowLevels.Contains("TTL_World") || (DateTime.Now - (DateTime)vars.TtlAddedAt).TotalSeconds <= 0.5))
    {
        string quitKind = "";
        if (prevLevels.Contains("TAN_World")) quitKind = "kobolorr";
        else if (prevLevels.Contains("FOR200_Col") && prevLevels.Contains("FOR250_Col")) quitKind = "rehab";
        if (quitKind != "")
        {
            if (!settings["opt_quit_relog"]) Fire(quitKind == "kobolorr" ? "kob_kobolorr_end" : "kob_rehab_tower_quitout");
            vars.RelogKind = quitKind;
            vars.RelogState = 1;
        }
    }
    // Relog started loading: the title-screen world unloads after a tracked quit-out.
    if ((int)vars.RelogState == 1 && removed.Contains("TTL_World")) vars.RelogState = 2;
}

start
{
    return vars.StartNow;
}

split
{
    return vars.SplitNow;
}

exit
{
    try { vars.Cts.Cancel(); } catch { }
}

shutdown
{
    try { vars.Cts.Cancel(); } catch { }
}
