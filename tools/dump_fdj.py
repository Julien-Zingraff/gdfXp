import json, sys, lupa
from lupa import LuaRuntime
root = sys.argv[1]
L = LuaRuntime(unpack_returned_tuples=True)
L.execute('''
FDJ = { Constants = { ALBA_FAIRMOON_LOCATION = "Alba Fairmoon, Sentinel Hill inn, Westfall" } }
ForeverDungeonJournal_NS = FDJ
GetLocale = function() return "enUS" end
UnitFactionGroup = function() return "Alliance","Alliance" end
local mt = {}
mt.__index = function(t,k) local v = setmetatable({}, mt); rawset(t,k,v); return v end
FDJ.FOREVER_QUEST_XP_FALLBACK = {}
C_Timer = { After = function() end }
CreateFrame = function() return setmetatable({}, {__index=function() return function() end end}) end
''')
files = ["Dungeons","SharedLoot","DungeonEntrances","DungeonRoutes","Bosses","QuestMaps","QuestChains","QuestRewards","QuestShareability","QuestUpdates"]
files = ["Data/" + f for f in files] + ["Localization/Content_frFR"]
for f in files:
    src = open(f"{root}/{f}.lua", encoding="utf-8").read()
    try:
        fn = L.eval("function(src, name) local f, e = (loadstring or load)(src, name) if not f then error(e) end return f('ForeverDungeonJournal', FDJ) end")
        fn(src, f)
    except Exception as e:
        print("ERR", f, e, file=sys.stderr)
def conv(o, depth=0):
    if lupa.lua_type(o) == 'table':
        keys = list(o.keys())
        if keys and all(isinstance(k,int) for k in keys) and sorted(keys)==list(range(1,len(keys)+1)):
            return [conv(o[k]) for k in sorted(keys)]
        return {str(k): conv(v) for k,v in o.items() if lupa.lua_type(v) != 'function'}
    return o
FDJ = L.globals().FDJ
out = {k: conv(FDJ[k]) for k in ["DB","ORDER","QUEST_PREREQ_CHAINS","QUEST_PREREQ_DETAILS","QUEST_START_MAPS","ContentLocales"] if FDJ[k] is not None}
for k in FDJ.keys():
    if 'ENTR' in str(k).upper(): out[str(k)] = conv(FDJ[k])
json.dump(out, open(sys.argv[2] if len(sys.argv) > 2 else "fdj.json","w",encoding="utf-8"), ensure_ascii=False, indent=1)
print(list(out.keys()))
