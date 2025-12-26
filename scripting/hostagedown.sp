#include <sourcemod>
#include <cstrike>
#include <morecolors>
// Extended chat color support (MoreColors)

#define PLUGIN_VERSION "2.0"

#pragma semicolon 1
#pragma newdecls required

public Plugin myinfo =
{
    name        = "Hostage Down!",
    author      = "dalto, Ballganda",
    description = "Displays a message letting you know who killed a hostage",
    version     = PLUGIN_VERSION,
    url         = "https://github.com/Ballganda/SourceMod-HostageDown"
};

ConVar g_cvEnablePlugin;
ConVar g_cvColorCT;
ConVar g_cvColorT;
ConVar g_cvColorNone;
ConVar g_cvColorPrefix;
ConVar g_cvPrefix;
ConVar g_cvColorMessage;
ConVar g_cvMessage;
ConVar g_cvAdminOnly;
ConVar g_cvAdminFlag;
// Cached admin flag bitmask (parsed from cvar)
int g_iRequiredAdminFlags = 0;


public void OnPluginStart()
{
    g_cvEnablePlugin = CreateConVar("sm_hostagedown_enable", "1", "sm_hostagedown_enable enables the plugin <1|0>", FCVAR_PLUGIN, true, 0.0, true, 1.0);
    g_cvColorCT      = CreateConVar("sm_hostagedown_color_ct", "{blue}", "Color tag for CT player name (MoreColors)");
    g_cvColorT       = CreateConVar("sm_hostagedown_color_t", "{red}", "Color tag for Terrorist player name (MoreColors)");
    g_cvColorNone    = CreateConVar("sm_hostagedown_color_none", "{peachpuff}", "Color tag for no-team / spectator name (MoreColors)");
    g_cvColorPrefix  = CreateConVar("sm_hostagedown_color_prefix", "{green}", "Color tag for message prefix (MoreColors)");
    g_cvPrefix       = CreateConVar("sm_hostagedown_prefix", "HostageDown", "Prefix for message inside [], char 32 limit");
	g_cvColorMessage = CreateConVar("sm_hostagedown_color_message", "{pink}", "Color tag for message text (MoreColors)");
    g_cvMessage      = CreateConVar("sm_hostagedown_message", "Killed a hostage!!!", "Message for killing hostage, char 64 limit");
    g_cvAdminOnly    = CreateConVar("sm_hostagedown_admin_only", "0", "Only show message to admins with required flag <1|0>");
    g_cvAdminFlag    = CreateConVar("sm_hostagedown_admin_flag", "o", "Admin flag required to see message (default: custom1)");

	
    CreateConVar("sm_hostagedown_version", PLUGIN_VERSION, "Hostage Down Version", FCVAR_PLUGIN | FCVAR_SPONLY | FCVAR_REPLICATED | FCVAR_NOTIFY);
    
    // Cache admin flags at startup
    UpdateAdminFlagCache();

    HookEvent("hostage_killed", EventHostageKilled, EventHookMode_Post);
}

// Re-cache admin flags when configs are executed/reloaded
public void OnConfigsExecuted()
{
    UpdateAdminFlagCache();
}

// Parse admin flag cvar into cached bitmask
void UpdateAdminFlagCache()
{
    char flagString[8];
    g_cvAdminFlag.GetString(flagString, sizeof(flagString));
    g_iRequiredAdminFlags = ReadFlagString(flagString);
}

// Fired when a hostage is killed
public Action EventHostageKilled(Event event, const char[] name, bool dontBroadcast)
{
    // Early exit if plugin disabled
    if (!g_cvEnablePlugin.BoolValue)
    {
        return Plugin_Continue;
    }

    // Resolve client who killed the hostage
    int client = GetClientOfUserId(event.GetInt("userid"));

    if (client <= 0 || !IsClientInGame(client))
    {
        return Plugin_Continue;
    }

    char clientName[MAX_NAME_LENGTH];
    GetClientName(client, clientName, sizeof(clientName));

    // Team tag for display (CT/T/S)
    char teamTag[8];
    strcopy(teamTag, sizeof(teamTag), "S");

    char colorTag[32];

    // Determine client team
    int team = GetClientTeam(client);

    if (team == CS_TEAM_CT)
    {
        g_cvColorCT.GetString(colorTag, sizeof(colorTag));
        strcopy(teamTag, sizeof(teamTag), "CT");
    }
    else if (team == CS_TEAM_T)
    {
        g_cvColorT.GetString(colorTag, sizeof(colorTag));
        strcopy(teamTag, sizeof(teamTag), "T");
    }
    else
    {
        g_cvColorNone.GetString(colorTag, sizeof(colorTag));
        strcopy(teamTag, sizeof(teamTag), "S");
    }

    // Check if admin-only visibility is enabled
    bool adminOnly = g_cvAdminOnly.BoolValue;

    char colorPrefix[32];
	char prefix[32];
    char colorMessage[32];
	char message[64];

    g_cvColorPrefix.GetString(colorPrefix, sizeof(colorPrefix));
	g_cvPrefix.GetString(prefix, sizeof(prefix));
    g_cvColorMessage.GetString(colorMessage, sizeof(colorMessage));
	g_cvMessage.GetString(message, sizeof(message));

    // Print message to everyone
    if (!adminOnly)
    {
        CPrintToChatAll("%s[%s]%s[%s|%s] %s%s", colorPrefix, prefix, colorTag, teamTag, clientName, colorMessage, message);
    }
    // Print message only to clients with required admin flag
    else
    {
        for (int i = 1; i <= MaxClients; i++)
        {
            if (!IsClientInGame(i)) continue;
            if (g_iRequiredAdminFlags != 0 && (GetUserFlagBits(i) & g_iRequiredAdminFlags) == 0) continue;
            CPrintToChat(i, "%s[%s]%s[%s|%s] %s%s", colorPrefix, prefix, colorTag, teamTag, clientName, colorMessage, message);
        }
    }

    return Plugin_Continue;
}
