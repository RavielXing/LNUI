local _,rematch = ...
local L = rematch.localization
local C = rematch.constants


rematch.layout.definitions = {


    {
        mode=0,view="minimized", 
        width=C.PANEL_MINIMIZED_WIDTH,height=C.PANEL_MINIMIZED_HEIGHT,hasTempTarget=true,
        panels={
            {"LoadedTeamPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","TOPRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT},
            {"MiniLoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },
    {
        mode=0,view="minimized",subview="target", 
        width=C.PANEL_MINIMIZED_WIDTH,height=C.PANEL_MINIMIZED_HEIGHT+2+C.PANEL_SHORT_TARGET_HEIGHT,hasTempTarget=true,
        panels={
            {"LoadedTeamPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","TOPRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT},
            {"LoadedTargetPanel","TOPLEFT","Canvas","BOTTOMLEFT",0,C.PANEL_SHORT_TARGET_HEIGHT,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0},
            {"MiniLoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTargetPanel","TOPRIGHT",0,2}
        }
    },


    {
        mode=1,view="pets", 
        width=C.PANEL_SINGLE_WIDTH,height=C.PANEL_HEIGHT,tab=L["TAB_PETS"],hasTempTarget=true,
        panels={
            {"LoadedTeamPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","TOPRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT},
            {"MiniLoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTeamPanel","BOTTOMRIGHT",0,-C.PANEL_MINILOADOUT_HEIGHT-2},
            {"PetsPanel","TOPLEFT","MiniLoadoutPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },
    {
        mode=1,view="pets",subview="target", 
        width=C.PANEL_SINGLE_WIDTH,height=C.PANEL_HEIGHT,tab=L["TAB_PETS"],hasTempTarget=true,
        panels={
            {"LoadedTeamPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","TOPRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT},
            {"MiniLoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTeamPanel","BOTTOMRIGHT",0,-C.PANEL_MINILOADOUT_HEIGHT-2},
            {"LoadedTargetPanel","TOPLEFT","MiniLoadoutPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","MiniLoadoutPanel","BOTTOMRIGHT",0,-C.PANEL_SHORT_TARGET_HEIGHT-2},
            {"PetsPanel","TOPLEFT","LoadedTargetPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },
    {
        mode=1,view="teams", 
        width=C.PANEL_SINGLE_WIDTH,height=C.PANEL_HEIGHT,tab=L["TAB_TEAMS"],hasTempTarget=true,
        panels={
            {"LoadedTeamPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","TOPRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT},
            {"MiniLoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTeamPanel","BOTTOMRIGHT",0,-C.PANEL_MINILOADOUT_HEIGHT-2},
            {"TeamsPanel","TOPLEFT","MiniLoadoutPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },
    {
        mode=1,view="teams",subview="target", 
        width=C.PANEL_SINGLE_WIDTH,height=C.PANEL_HEIGHT,tab=L["TAB_TEAMS"],hasTempTarget=true,
        panels={
            {"LoadedTeamPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","TOPRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT},
            {"MiniLoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTeamPanel","BOTTOMRIGHT",0,-C.PANEL_MINILOADOUT_HEIGHT-2},
            {"LoadedTargetPanel","TOPLEFT","MiniLoadoutPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","MiniLoadoutPanel","BOTTOMRIGHT",0,-C.PANEL_SHORT_TARGET_HEIGHT-2},
            {"TeamsPanel","TOPLEFT","LoadedTargetPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },
    {
        mode=1,view="targets", 
        width=C.PANEL_SINGLE_WIDTH,height=C.PANEL_HEIGHT,tab=L["TAB_TARGETS"],hasTempTarget=true,
        panels={
            {"LoadedTeamPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","TOPRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT},
            {"MiniLoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTeamPanel","BOTTOMRIGHT",0,-C.PANEL_MINILOADOUT_HEIGHT-2},
            {"TargetsPanel","TOPLEFT","MiniLoadoutPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },
    {
        mode=1,view="targets",subview="target", 
        width=C.PANEL_SINGLE_WIDTH,height=C.PANEL_HEIGHT,tab=L["TAB_TARGETS"],hasTempTarget=true,
        panels={
            {"LoadedTeamPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","TOPRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT},
            {"MiniLoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTeamPanel","BOTTOMRIGHT",0,-C.PANEL_MINILOADOUT_HEIGHT-2},
            {"LoadedTargetPanel","TOPLEFT","MiniLoadoutPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","MiniLoadoutPanel","BOTTOMRIGHT",0,-C.PANEL_SHORT_TARGET_HEIGHT-2},
            {"TargetsPanel","TOPLEFT","LoadedTargetPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },
    {
        mode=1,view="queue", 
        width=C.PANEL_SINGLE_WIDTH,height=C.PANEL_HEIGHT,tab=L["TAB_QUEUE"],hasTempTarget=true,
        panels={
            {"LoadedTeamPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","TOPRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT},
            {"MiniLoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTeamPanel","BOTTOMRIGHT",0,-C.PANEL_MINILOADOUT_HEIGHT-2},
            {"QueuePanel","TOPLEFT","MiniLoadoutPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },
    {
        mode=1,view="queue",subview="target", 
        width=C.PANEL_SINGLE_WIDTH,height=C.PANEL_HEIGHT,tab=L["TAB_QUEUE"],hasTempTarget=true,
        panels={
            {"LoadedTeamPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","TOPRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT},
            {"MiniLoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTeamPanel","BOTTOMRIGHT",0,-C.PANEL_MINILOADOUT_HEIGHT-2},
            {"LoadedTargetPanel","TOPLEFT","MiniLoadoutPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","MiniLoadoutPanel","BOTTOMRIGHT",0,-C.PANEL_SHORT_TARGET_HEIGHT-2},
            {"QueuePanel","TOPLEFT","LoadedTargetPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },
    {
        mode=1,view="options", 
        width=C.PANEL_SINGLE_WIDTH,height=C.PANEL_HEIGHT,tab=L["TAB_OPTIONS"],
        panels={
            {"OptionsPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },


    {
        mode=2,view="pets", 
        width=C.PANEL_WIDTH*2+2,height=C.PANEL_HEIGHT,tab=L["TAB_PETS"],
        panels={
            {"PetsPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","BOTTOM",-1,0},
            {"LoadedTargetPanel","TOPLEFT","Canvas","TOP",1,0,"BOTTOMRIGHT","Canvas","TOPRIGHT",0,-C.PANEL_TARGET_HEIGHT},
            {"LoadedTeamPanel","TOPLEFT","LoadedTargetPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTargetPanel","BOTTOMRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT-2},
            {"LoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },
    {
        mode=2,view="teams", 
        width=C.PANEL_WIDTH*2+2,height=C.PANEL_HEIGHT,tab=L["TAB_TEAMS"],
        panels = {
            {"LoadedTargetPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","TOP",-1,-C.PANEL_TARGET_HEIGHT},
            {"LoadedTeamPanel","TOPLEFT","LoadedTargetPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTargetPanel","BOTTOMRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT-2},
            {"LoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOM",-1,0},
            {"TeamsPanel","TOPLEFT","Canvas","TOP",1,0,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },
    {
        mode=2,view="targets", 
        width=C.PANEL_WIDTH*2+2,height=C.PANEL_HEIGHT,tab=L["TAB_TARGETS"],
        panels = {
            {"LoadedTargetPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","TOP",-1,-C.PANEL_TARGET_HEIGHT},
            {"LoadedTeamPanel","TOPLEFT","LoadedTargetPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTargetPanel","BOTTOMRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT-2},
            {"LoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOM",-1,0},
            {"TargetsPanel","TOPLEFT","Canvas","TOP",1,0,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },
    {
        mode=2,view="queue", 
        width=C.PANEL_WIDTH*2+2,height=C.PANEL_HEIGHT,tab=L["TAB_QUEUE"],hasTempTarget=true,
        panels={
            {"PetsPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","BOTTOM",-1,0},
            {"LoadedTeamPanel","TOPLEFT","Canvas","TOP",1,0,"BOTTOMRIGHT","Canvas","TOPRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT},
            {"MiniLoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTeamPanel","BOTTOMRIGHT",0,-C.PANEL_MINILOADOUT_HEIGHT-2},
            {"QueuePanel","TOPLEFT","MiniLoadoutPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },
    {
        mode=2,view="queue",subview="target", 
        width=C.PANEL_WIDTH*2+2,height=C.PANEL_HEIGHT,tab=L["TAB_QUEUE"],hasTempTarget=true,
        panels = {
            {"PetsPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","BOTTOM",-1,0},
            {"LoadedTeamPanel","TOPLEFT","Canvas","TOP",1,0,"BOTTOMRIGHT","Canvas","TOPRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT},
            {"MiniLoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTeamPanel","BOTTOMRIGHT",0,-C.PANEL_MINILOADOUT_HEIGHT-2},
            {"LoadedTargetPanel","TOPLEFT","MiniLoadoutPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","MiniLoadoutPanel","BOTTOMRIGHT",0,-C.PANEL_SHORT_TARGET_HEIGHT-2},
            {"QueuePanel","TOPLEFT","LoadedTargetPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },
    {
        mode=2,view="options", 
        width=C.PANEL_WIDTH*2+2,height=C.PANEL_HEIGHT,tab=L["TAB_OPTIONS"],
        panels = {
            {"LoadedTargetPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","TOP",-1,-C.PANEL_TARGET_HEIGHT},
            {"LoadedTeamPanel","TOPLEFT","LoadedTargetPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTargetPanel","BOTTOMRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT-2},
            {"LoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","Canvas","BOTTOM",-1,0},
            {"OptionsPanel","TOPLEFT","Canvas","TOP",1,0,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0}
        }
    },


    {
        mode=3,view="teams", 
        width=C.PANEL_WIDTH*3+4,height=C.PANEL_HEIGHT,tab=L["TAB_TEAMS"],
        panels = {
            {"PetsPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","BOTTOMLEFT",C.PANEL_WIDTH,0},
            {"TeamsPanel","TOPLEFT","Canvas","TOPRIGHT",-C.PANEL_WIDTH,0,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0},
            {"LoadedTargetPanel","TOPLEFT","PetsPanel","TOPRIGHT",2,0,"BOTTOMRIGHT","TeamsPanel","TOPLEFT",-2,-C.PANEL_TARGET_HEIGHT},
            {"LoadedTeamPanel","TOPLEFT","LoadedTargetPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTargetPanel","BOTTOMRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT-2},
            {"LoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","TeamsPanel","BOTTOMLEFT",-2,0}
        }
    },
    {
        mode=3,view="targets", 
        width=C.PANEL_WIDTH*3+4,height=C.PANEL_HEIGHT,tab=L["TAB_TARGETS"],
        panels = {
            {"PetsPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","BOTTOMLEFT",C.PANEL_WIDTH,0},
            {"TargetsPanel","TOPLEFT","Canvas","TOPRIGHT",-C.PANEL_WIDTH,0,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0},
            {"LoadedTargetPanel","TOPLEFT","PetsPanel","TOPRIGHT",2,0,"BOTTOMRIGHT","TargetsPanel","TOPLEFT",-2,-C.PANEL_TARGET_HEIGHT},
            {"LoadedTeamPanel","TOPLEFT","LoadedTargetPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTargetPanel","BOTTOMRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT-2},
            {"LoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","TargetsPanel","BOTTOMLEFT",-2,0}
        }
    },
    {
        mode=3,view="queue", 
        width=C.PANEL_WIDTH*3+4,height=C.PANEL_HEIGHT,tab=L["TAB_QUEUE"],
        panels = {
            {"PetsPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","BOTTOMLEFT",C.PANEL_WIDTH,0},
            {"QueuePanel","TOPLEFT","Canvas","TOPRIGHT",-C.PANEL_WIDTH,0,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0},
            {"LoadedTargetPanel","TOPLEFT","PetsPanel","TOPRIGHT",2,0,"BOTTOMRIGHT","QueuePanel","TOPLEFT",-2,-C.PANEL_TARGET_HEIGHT},
            {"LoadedTeamPanel","TOPLEFT","LoadedTargetPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTargetPanel","BOTTOMRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT-2},
            {"LoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","QueuePanel","BOTTOMLEFT",-2,0}
        }
    },
    {
        mode=3,view="options", 
        width=C.PANEL_WIDTH*3+4,height=C.PANEL_HEIGHT,tab=L["TAB_OPTIONS"],
        panels = {
            {"PetsPanel","TOPLEFT","Canvas","TOPLEFT",0,0,"BOTTOMRIGHT","Canvas","BOTTOMLEFT",C.PANEL_WIDTH,0},
            {"OptionsPanel","TOPLEFT","Canvas","TOPRIGHT",-C.PANEL_WIDTH,0,"BOTTOMRIGHT","Canvas","BOTTOMRIGHT",0,0},
            {"LoadedTargetPanel","TOPLEFT","PetsPanel","TOPRIGHT",2,0,"BOTTOMRIGHT","OptionsPanel","TOPLEFT",-2,-C.PANEL_TARGET_HEIGHT},
            {"LoadedTeamPanel","TOPLEFT","LoadedTargetPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","LoadedTargetPanel","BOTTOMRIGHT",0,-C.PANEL_LOADEDTEAM_HEIGHT-2},
            {"LoadoutPanel","TOPLEFT","LoadedTeamPanel","BOTTOMLEFT",0,-2,"BOTTOMRIGHT","OptionsPanel","BOTTOMLEFT",-2,0}
        }
    },
}
