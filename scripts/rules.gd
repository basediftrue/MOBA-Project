extends RefCounted
## The match runs without a screen or audio. All fights, timers, rewards and
## AI decisions live here, so changing the art never changes the drop odds.

const LIMIT = 2700.0
const LANE = 0.0
# The two sides and the one hero each side plays. Heroes 1 to 4 are hidden.
const TEAM_NAMES = ["Alliance","Horde"]
const TEAM_HEROES = [0,5]
const NAMES = ["Brass Deacon","Frost Mage","Paladin","Dreadlord","Alchemist","Chieftain"]
const SKILLS = ["Censure","Frost Nova","Holy Light","Swarm","Acid Bomb","Shock Wave"]
const SPECIALS = ["Bell of Judgment","Frost Wave","Call to Arms","Inferno","Transmute","Reincarnation"]
const HERO_INFO = [
 ["Litany of Haste speeds up nearby allies.", "Censure marks enemies so allies hit them 20% harder.", "Bell of Judgment stuns and silences a wide area."],
 ["Brilliance restores mana.", "Frost Nova delays enemy attacks.", "Frost Wave damages and stuns nearby enemies."],
 ["Steadfast Presence grants armor.", "Holy Light strikes and heals nearby allies.", "Call two guardians into battle."],
 ["Vampiric Aura heals you and nearby melee troops.", "Swarm drains life from enemies in its area.", "Inferno summons an empowered guardian."],
 ["Chemical Rage improves attack speed.", "Acid Bomb weakens armor.", "Convert a selected enemy troop into gold."],
 ["Endurance Aura speeds up nearby allies.", "Shockwave hits a group of enemies.", "Reincarnation restores life after a lethal hit."]]
const TONES = [Color("fff0ae"),Color("86dcff"),Color("ffce65"),Color("d594ff"),Color("b5f551"),Color("ffaa69")]
const CYCLES = [5.0,3.7,5.0,5.0,5.0,4.5]
const SPECIAL_CD = [28.0,18.0,19.0,36.0,21.0,16.0]
const CORE_ZONE = 830.0
const RANGE = 550.0
const BURST_CD = 5.0
const BLINK_CD = 4.0
const HERO_HP = 110.0
const HERO_DAMAGE = 8
const TEAL = Color("69ffe0")
const RED = Color("ff8269")
const GOLD = Color("ffd581")
const LILAC = Color("edacff")
const FORTS = [[0,Vector2(-6144,-3008),2], [0,Vector2(-4864,0),1], [0,Vector2(-6272,-256),1], [0,Vector2(-5952,-3584),0], [0,Vector2(-1536,-1536),0], [0,Vector2(-5312,4800),0], [0,Vector2(-1536,1536),0], [0,Vector2(-7744,-3072),3], [0,Vector2(-7680,-2048),3], [0,Vector2(-4928,-3584),0], [0,Vector2(-6272,256),1], [0,Vector2(-2368,-3136),0], [0,Vector2(-4032,-384),1], [0,Vector2(-3136,0),1], [0,Vector2(-6144,-2112),2], [0,Vector2(-3136,-2368),0], [0,Vector2(-5376,0),3], [0,Vector2(-3136,-384),1], [0,Vector2(-7936,-2560),3], [0,Vector2(-7168,3072),1], [0,Vector2(-7168,1984),1], [0,Vector2(-6976,-2560),1], [0,Vector2(-1024,5120),0], [0,Vector2(-1088,-5120),0], [0,Vector2(-3136,448),1], [0,Vector2(-3648,-4416),0], [0,Vector2(-4416,-3648),0], [0,Vector2(-3072,-3072),0], [0,Vector2(-4032,448),1], [0,Vector2(-5248,-4672),0], [0,Vector2(-6656,-2304),3], [0,Vector2(-6656,-2816),3], [0,Vector2(-6144,2112),2], [0,Vector2(-7744,3072),3], [0,Vector2(-6144,3008),2], [0,Vector2(-8000,2560),3], [0,Vector2(-7808,1984),3], [0,Vector2(-7104,-3072),1], [0,Vector2(-6656,2816),3], [0,Vector2(-5952,3648),0], [0,Vector2(-4928,3648),0], [0,Vector2(-3136,2368),0], [0,Vector2(-2368,3136),0], [0,Vector2(-3008,3776),0], [0,Vector2(-3648,4416),0], [0,Vector2(-7040,2560),1], [0,Vector2(-2944,-3776),0], [0,Vector2(-5632,-2560),2], [0,Vector2(-5568,2560),2], [0,Vector2(-7104,-2048),1], [0,Vector2(-6656,2304),3], [0,Vector2(-4928,-2560),2], [0,Vector2(-4928,2560),2], [0,Vector2(-3072,3072),0], [0,Vector2(-4736,-640),3], [0,Vector2(-4736,640),3], [0,Vector2(-4416,3648),0], [1,Vector2(4800,768),3], [1,Vector2(6144,-320),1], [1,Vector2(1536,-1536),0], [1,Vector2(2368,-3200),0], [1,Vector2(3136,-2368),0], [1,Vector2(1024,5120),0], [1,Vector2(6144,448),1], [1,Vector2(7744,-2048),3], [1,Vector2(1088,-5120),0], [1,Vector2(6144,-2944),2], [1,Vector2(6976,-2560),1], [1,Vector2(7232,-3136),1], [1,Vector2(7936,-2560),3], [1,Vector2(4800,-768),3], [1,Vector2(7232,-2048),1], [1,Vector2(7680,2048),3], [1,Vector2(7744,-3136),3], [1,Vector2(7680,3072),3], [1,Vector2(7872,2560),3], [1,Vector2(6976,2560),1], [1,Vector2(7168,2048),1], [1,Vector2(4864,0),1], [1,Vector2(5376,0),3], [1,Vector2(5376,4736),0], [1,Vector2(3264,0),1], [1,Vector2(4096,512),1], [1,Vector2(3392,512),1], [1,Vector2(2880,-3776),0], [1,Vector2(5504,-2560),2], [1,Vector2(6144,-2176),2], [1,Vector2(3328,-448),1], [1,Vector2(4992,-2560),2], [1,Vector2(6656,2304),3], [1,Vector2(4096,-448),1], [1,Vector2(6656,2816),3], [1,Vector2(7232,3072),1], [1,Vector2(3008,3776),0], [1,Vector2(5312,-4736),0], [1,Vector2(6656,-2304),3], [1,Vector2(4416,-3648),0], [1,Vector2(4928,-3584),0], [1,Vector2(5952,-3584),0], [1,Vector2(3072,3072),0], [1,Vector2(1536,1536),0], [1,Vector2(5952,3648),0], [1,Vector2(3136,2368),0], [1,Vector2(6656,-2816),3], [1,Vector2(3712,4416),0], [1,Vector2(4416,3648),0], [1,Vector2(3648,-4416),0], [1,Vector2(4928,3648),0], [1,Vector2(2368,3136),0], [1,Vector2(3136,-3136),0], [1,Vector2(5504,2560),2], [1,Vector2(4992,2560),2], [1,Vector2(6144,2944),2], [1,Vector2(6144,2176),2]]
# Values adapted from the supplied v3.99K unit, ability, item and trigger data.
const ATTR = [
	[18,27,30],
	[18,27,39],
	[22,27,29],
	[24,28,25],
	[22,18,18],
	[18,24,28],
	[22,24,24]
]
const GROWTH = [
	[2.45,2.75,6.4],
	[2.5,2.5,4.8],
	[4.0,2.72,2.6],
	[3.7,1.9,2.1],
	[4.0,1.6,2.6],
	[3.3,2.2,2.6],
	[3.5,2.5,2.5]
]
const BAT = [
	[30,1.78,378],
	[30,1.82,404],
	[30,1.84,412],
	[40,1.82,407],
	[20,1.88,404],
	[34,1.91,392],
	[35,1.8,390]
]
const EDICT = [
	[100,50,5],
	[160,90,6],
	[220,130,7],
	[280,170,8],
	[340,210,9],
	[400,250,10],
	[460,290,11],
	[520,330,12],
	[580,370,13],
	[640,410,14],
	[700,450,15],
	[760,490,16],
	[820,530,17],
	[880,570,18],
	[940,610,19],
	[1000,650,20],
	[1060,690,21],
	[1120,730,22],
	[1180,770,23],
	[1240,810,24]
]
# Brass Deacon. These numbers are first guesses to tune in play.
const CENSURE_MARK = 4.0
const CENSURE_BONUS = 1.2
const RITES_CD = 9.0
const RITES_EXECUTE = 0.3
const BELL_RADIUS = 450.0
const BELL_COST = [150,200,250]
const BELL_CD = [100,85,70]
const BLINK_TIME = [
	30.0,
	29.1,
	28.2,
	27.3,
	26.4,
	25.5,
	24.6,
	23.7,
	22.8,
	21.9,
	21.0,
	20.1,
	19.2,
	18.3,
	17.4,
	16.5,
	15.6,
	14.7,
	13.8,
	12.9
]
const ENDURANCE = [
	[0.02,0.05],
	[0.03,0.09],
	[0.04,0.13],
	[0.05,0.17],
	[0.06,0.21],
	[0.07,0.25],
	[0.08,0.29],
	[0.09,0.33],
	[0.1,0.37],
	[0.11,0.41],
	[0.12,0.45],
	[0.13,0.49],
	[0.14,0.53],
	[0.15,0.57],
	[0.16,0.61],
	[0.17,0.65],
	[0.18,0.69],
	[0.19,0.73],
	[0.2,0.77],
	[0.21,0.81]
]
const ID = {"desc":0,"stel":1,"I03T":2,"I000":3,"I020":4,"I003":5,"I02A":6,"I005":7,"I007":8,"I008":9,"I00R":10,"I011":11,"I00Q":12,"I01K":13,"I03V":14,"I00N":15,"I00W":16,"I00T":17,"I00U":18,"I00Y":19,"I00O":20,"olig":21,"ofir":22,"oven":23,"ocor":24,"ofro":25,"oslo":26,"spsh":27,"rwiz":28,"gemt":29,"rlif":30,"I045":31,"I040":32,"I03Z":33,"I00V":34,"I01F":35,"I00J":36,"I00G":37,"tpow":38,"manh":39,"I00I":40,"I03O":41,"I02O":42,"I01Q":43,"I03W":44,"I01S":45,"I00E":46,"I00C":47,"I00D":48,"I00B":49,"I00A":50,"I048":51,"I042":52,"I00M":53,"I041":54,"I03U":55,"I047":56,"I01R":57,"I004":58,"I02J":59,"I006":60,"I03N":61,"I03M":62,"I044":63,"wneu":64,"I001":65,"I002":66,"I009":67,"I019":68,"I00L":69,"I01A":70,"I03X":71,"I01E":72,"I02N":73,"I02B":74,"I02D":75,"I02E":76,"I02F":77,"I038":78,"I03I":79,"I023":80,"I024":81,"I022":82,"I021":83,"I01Z":84,"I01Y":85,"pghe":86,"pgma":87,"phea":88,"pman":89,"pams":90,"pinv":91,"vamp":92,"hslv":93,"pres":94,"shar":95,"fgdg":96,"scav":97,"I014":98,"I016":99,"I017":100,"I01B":101,"I026":102,"I00K":103,"I01W":104,"I01J":105,"I010":106,"I02M":107,"I02S":108,"I02U":109,"I01D":110}
const VENDORS = [
	"Market",
	"Artifacts",
	"Orb trader",
	"Library",
	"Kung-Fu Panda",
	"Magi's Vault"
]
const STOCK = [
	[0,1,2,3,4,5,6,7,8,9],
	[10,11,12,13,14,15,16,17,18,19,20],
	[21,22,23,24,25,26,27,28,29,30],
	[31,32,33,34,35,36,37,38,39,40],
	[41,42,43,44,45,46,47,48,49,50],
	[51,52,53,54]
]
const RECIPES = [
	[55,[14,44,29,2]],
	[56,[1,29,51]],
	[57,[19,10,45]],
	[58,[15,22,9,50]],
	[59,[12,8,9,43]],
	[60,[13,24,5,41]],
	[61,[17,26,6,49]],
	[62,[27,28,6,33]],
	[63,[30,3,24,31]],
	[64,[9,3,21,32]],
	[65,[11,21,7,47]],
	[66,[20,25,3,48]],
	[67,[16,23,4,46]],
	[69,[3,22,68,34]],
	[72,[70,71,7,35]],
	[73,[18,3,6,42]]
]
const STORES = [
	[0,0,-8000.0,-0.0],
	[1,0,-8111.9,-451.2],
	[2,0,-8037.2,660.8],
	[3,0,-7744.0,-768.0],
	[4,0,-8035.5,-821.7],
	[5,0,-8038.3,399.2],
	[0,1,8064.0,-64.0],
	[1,1,8035.2,-503.0],
	[2,1,8056.5,685.5],
	[3,1,7936.0,-832.0],
	[4,1,7680.0,-832.0],
	[5,1,8049.5,425.6]
]
const ITEMS = [
	["Kelen's Dagger of Escape",0,0,0,0,0,0,"Blink toward the cursor",3000,0,0,0,0,0,0,0,"desc"],
	["Staff of Teleportation",1,0,0,0,0,0,"Allied troop or structure   4s channel    15s cooldown",150,0,0,0,0,0,0,0,"stel"],
	["Arcane Cover",2,0,0,0,0,0,"Spell immunity for 15s",12000,0,0,0,0,0,0,0,"I03T"],
	["Shield of Honor",3,20,0,0,15,0,"+20 Str  +15 armor",10000,0,0,0,0,0,0,0,"I000"],
	["Periapt of Power",4,16,16,16,0,0,"+16 Str  +16 Agi  +16 Int",10000,0,0,0,0,0,0,0,"I020"],
	["Mantle of Intelligence",5,0,0,45,0,0,"+45 Int  +500 HP",10000,500,0,0,0,0,0,0,"I003"],
	["Khadgar's Gem of Health",6,0,0,0,0,0,"+1000 HP",7000,1000,0,0,0,0,0,0,"I02A"],
	["Heart of Bloodfeather",7,0,28,0,0,0,"+28 Agi  +200 HP",10000,200,0,0,0,0,0,0,"I005"],
	["Gloves of Haste",8,0,0,0,0,0,"+65% attack speed",3000,0,0,65,0,0,0,0,"I007"],
	["Claws of Attack",9,0,0,0,0,50,"+50 damage",10000,0,0,0,0,0,0,0,"I008"],
	["Ancient Janggo of Endurance",18,0,0,0,0,0,"Aura   +75% attack rate   +25% movement",25000,0,0,0,0,0,0,0,"I00R"],
	["Boots of Quel'Thalas",19,0,60,0,0,0,"+60 Agi",22000,0,0,0,0,0,0,0,"I011"],
	["Hammer of Bash",20,0,0,0,0,0,"+35% attack speed  7.25% bash for 300",17000,0,0,35,0,0,0,0,"I00Q"],
	["Magic Wand",21,0,0,75,0,0,"+75 Int  +100% attack speed",23000,0,0,100,0,0,0,0,"I01K"],
	["Shield of Magic Protection",22,0,0,0,0,0,"30% spell resistance   Spell block every 20s",20000,0,0,0,0,0,0,0,"I03V"],
	["Blade of Death",23,0,0,0,0,0,"40% chance of a triple strike",21500,0,0,0,0,0,0,0,"I00N"],
	["Ring of Fineness",24,40,40,40,0,0,"+40 Str  +40 Agi  +40 Int",25000,0,0,0,0,0,0,0,"I00W"],
	["Mittens of Fire Hand",25,0,0,0,20,0,"+20 armor  +180% attack speed",16000,0,0,180,0,0,0,0,"I00T"],
	["Talisman of Evasion",26,0,0,0,0,0,"+20% evade",20000,0,0,0,0,0,20,0,"I00U"],
	["Warsong Battle Drums",27,0,0,0,0,0,"Aura   +55% attack damage",25000,0,0,0,0,0,0,0,"I00Y"],
	["Crown of Kings",28,70,0,0,20,0,"+70 Str  +20 armor",23000,0,0,0,0,0,0,0,"I00O"],
	["Orb of Lightning",12,0,0,0,0,6,"+6 damage  Lightning",3000,0,0,0,0,0,0,0,"olig"],
	["Orb of Fire",13,0,0,0,0,25,"+25 damage  Fire",3000,0,0,0,0,0,0,0,"ofir"],
	["Orb of Venom",14,0,0,0,0,5,"+5 damage  Venom",3000,0,0,0,0,0,0,0,"oven"],
	["Orb of Corruption",15,0,0,0,0,12,"+12 damage  Corruption",3000,0,0,0,0,0,0,0,"ocor"],
	["Orb of Frost",16,0,0,0,0,6,"+6 damage  Frost",3000,0,0,0,0,0,0,0,"ofro"],
	["Orb of Slow",17,0,0,0,0,6,"+6 damage  Slow",3000,0,0,0,0,0,0,0,"oslo"],
	["Amulet of Spell Shield",26,0,0,0,0,0,"Block a spell every 20s",2500,0,0,0,0,0,0,0,"spsh"],
	["Sobi Mask",2,0,0,0,0,0,"+50% mana regen",1500,0,0,0,0,50,0,0,"rwiz"],
	["Gem of True Seeing",29,0,0,0,0,0,"Reveals hidden units",2000,0,0,0,0,0,0,0,"gemt"],
	["Ring of Regeneration",24,0,0,0,0,0,"+8 HP/s",2000,0,0,0,8,0,0,0,"rlif"],
	["Scroll (Palantir)",30,0,0,0,0,0,"Combine with all the required parts",10000,0,0,0,0,0,0,2,"I045"],
	["Scroll (Wand of Neutralisation)",31,0,0,0,0,0,"Combine with all the required parts",10000,0,0,0,0,0,0,2,"I040"],
	["Scroll (Pendant of the Kirin Tor)",32,0,0,0,0,0,"Combine with all the required parts",10000,0,0,0,0,0,0,2,"I03Z"],
	["Scroll (Immolation of Gods)",30,0,0,0,0,0,"Combine with all the required parts",10000,0,0,0,0,0,0,2,"I00V"],
	["Scroll (Slippers of God)",31,0,0,0,0,0,"Combine with all the required parts",10000,0,0,0,0,0,0,2,"I01F"],
	["Tome of Intelligence +4",34,0,0,0,0,0,"Permanent   +4 Intelligence",1000,0,0,0,0,0,0,1,"I00J"],
	["Tome of Strength +4",33,0,0,0,0,0,"Permanent   +4 Strength",1100,0,0,0,0,0,0,1,"I00G"],
	["Tome of Knowledge",35,0,0,0,0,0,"Permanent   +4 to all attributes",2350,0,0,0,0,0,0,1,"tpow"],
	["Manual of Health",33,0,0,0,0,0,"Permanent   +50 max HP",2000,0,0,0,0,0,0,1,"manh"],
	["Tome of Agility +4",35,0,0,0,0,0,"Permanent   +4 Agility",1400,0,0,0,0,0,0,1,"I00I"],
	["Scroll (Arm of God WooJ)",32,0,0,0,0,0,"Combine with all the required parts",10000,0,0,0,0,0,0,2,"I03O"],
	["Scroll (Amulet of the Crescent Moon)",30,0,0,0,0,0,"Combine with all the required parts",10000,0,0,0,0,0,0,2,"I02O"],
	["Scroll (Crystal Hammer of MemriS)",31,0,0,0,0,0,"Combine with all the required parts",10000,0,0,0,0,0,0,2,"I01Q"],
	["Scroll (Arcanum Protection)",32,0,0,0,0,0,"Combine with all the required parts",10000,0,0,0,0,0,0,2,"I03W"],
	["Scroll (Holy Righteousness Aura)",30,0,0,0,0,0,"Combine with all the required parts",11500,0,0,0,0,0,0,2,"I01S"],
	["Scroll (Ring of Gods)",31,0,0,0,0,0,"Combine with all the required parts",10000,0,0,0,0,0,0,2,"I00E"],
	["Scroll (Boots of Gods)",32,0,0,0,0,0,"Combine with all the required parts",10000,0,0,0,0,0,0,2,"I00C"],
	["Scroll (Crown of Gods)",30,0,0,0,0,0,"Combine with all the required parts",10000,0,0,0,0,0,0,2,"I00D"],
	["Scroll (Gloves of the Death Lord)",31,0,0,0,0,0,"Combine with all the required parts",10000,0,0,0,0,0,0,2,"I00B"],
	["Scroll (Blade of Critical Death)",32,0,0,0,0,0,"Combine with all the required parts",10000,0,0,0,0,0,0,2,"I00A"],
	["Scroll (Staff of True Sight)",30,0,0,0,0,0,"Combine with all the required parts",100,0,0,0,0,0,0,2,"I048"],
	["Nourishment Salve",35,0,0,0,0,0,"550 HP and 400 mana over 18s",525,0,0,0,0,0,0,3,"I042"],
	["Lesser Potion of Healing",10,0,0,0,0,0,"Restore 425 HP",635,0,0,0,0,0,0,3,"I00M"],
	["Lesser Potion of Mana",11,0,0,0,0,0,"Restore 500 mana",300,0,0,0,0,0,0,3,"I041"],
	["Arcanum Protection",22,0,0,0,0,0,"Spell immunity   True sight   Teleport to ally",70000,0,0,0,0,0,0,0,"I03U"],
	["Staff of True Sight",1,0,0,0,0,0,"True sight   Teleport to ally",4000,0,0,0,0,0,0,0,"I047"],
	["Holy Righteousness Aura",27,0,0,0,0,0,"Aura   +85% damage   +100% attack speed   +30% move   +20 armor",90000,0,0,0,0,0,0,0,"I01R"],
	["Blade of Critical Death",23,0,0,0,0,0,"50% chance of a fivefold strike",60000,0,0,0,0,0,0,0,"I004"],
	["Crystal Hammer of MemriS",20,0,0,0,0,0,"+100% attack speed  11% bash for 450",60000,0,0,100,0,0,0,0,"I02J"],
	["Arm of God, WooJ",21,0,0,150,0,150,"+150 Int  +150 damage  +1500 HP  +200% attack speed",80000,1500,0,200,0,0,0,0,"I006"],
	["Gloves of The Death Lord",25,0,0,0,30,225,"+30 armor  +225 damage  +300% attack speed  Use for life steal",60000,0,0,300,0,0,0,0,"I03N"],
	["Pendant of the Kirin Tor",4,0,0,0,0,0,"+1200 HP  +1000 mana  +15 HP/s  Healing wave",34000,1200,1000,0,15,0,0,0,"I03M"],
	["Palantir",15,0,0,0,25,0,"+25 armor  +25 HP/s  Corruption",40000,0,0,0,25,0,0,0,"I044"],
	["Wand of Neutralisation",1,0,0,0,30,175,"+30 armor  +175 damage  +1000 HP",54000,1000,0,0,0,0,0,0,"wneu"],
	["Boots of Gods",19,0,120,0,0,100,"+120 Agi  +100 damage  +650 HP",70000,650,0,0,0,0,0,0,"I001"],
	["Crown of Gods",28,100,0,0,40,100,"+100 Str  +40 armor  +100 damage",60000,0,0,0,0,0,0,0,"I002"],
	["Ring of Gods",24,80,80,80,15,0,"+80 Str  +80 Agi  +80 Int  +15 armor  +15 HP/s  +75% mana regen",75000,0,0,0,15,75,0,0,"I009"],
	["Ring of Protection",24,0,0,0,10,0,"+10 armor",6500,0,0,0,0,0,0,0,"I019"],
	["Immolation of Gods",13,0,0,0,0,0,"Immolation   300 damage/s to nearby enemies",36000,0,0,0,0,0,0,0,"I00L"],
	["Slippers of Agility",19,0,30,0,0,0,"+30 Agi  +10% evade",10000,0,0,0,0,0,10,0,"I01A"],
	["Keen Dagger of Escape",0,0,0,0,0,0,"Keen blink",10000,0,0,0,0,0,0,0,"I03X"],
	["Slippers of God",19,0,35,0,0,0,"+35 Agi  +12.5% evade  Blink",50000,0,0,0,0,0,12.5,0,"I01E"],
	["Amulet of the Crescent Moon",4,0,0,0,20,0,"+20 armor  +2000 HP  +23.5% evade  50% spell resist",80000,2000,0,0,0,0,23.5,0,"I02N"],
	["Rune of Strength (+20 Strength)",29,0,0,0,0,0,"Permanent   +20 Strength",0,0,0,0,0,0,0,1,"I02B"],
	["Rune of Intelligence (+35 Intelligence)",29,0,0,0,0,0,"Permanent   +35 Intelligence",0,0,0,0,0,0,0,1,"I02D"],
	["Rune of Agility (+24 Agility)",29,0,0,0,0,0,"Permanent   +24 Agility",0,0,0,0,0,0,0,1,"I02E"],
	["Rune of Damage (+50 Damage)",29,0,0,0,0,0,"Permanent   +50 damage",0,0,0,0,0,0,0,1,"I02F"],
	["Rune of Strength (+30 Strength)",29,0,0,0,0,0,"Permanent   +30 Strength",0,0,0,0,0,0,0,1,"I038"],
	["Rune of Sundries (+15 Agility, Strength, Intelligence)",29,0,0,0,0,0,"Permanent   +15 to all attributes",0,0,0,0,0,0,0,1,"I03I"],
	["Imperial",6,0,0,0,0,0,"Permanent   +1000 gold",0,0,0,0,0,0,0,1,"I023"],
	["Imperial",6,0,0,0,0,0,"Permanent   +2000 gold",0,0,0,0,0,0,0,1,"I024"],
	["Enhanced Vampiric Potion",10,0,0,0,0,0,"28% life steal for 20s",2500,0,0,0,0,0,0,3,"I022"],
	["Enhanced Potion of Invisibility",11,0,0,0,0,0,"Hide for 8s",2500,0,0,0,0,0,0,3,"I021"],
	["Enhanced Potion of Mana",11,0,0,0,0,0,"Restore 1500 mana",2500,0,0,0,0,0,0,3,"I01Z"],
	["Enhanced Potion of Healing",10,0,0,0,0,0,"Restore 1500 HP",2500,0,0,0,0,0,0,3,"I01Y"],
	["Greater Healing",10,0,0,0,0,0,"Restore 800 HP",3000,0,0,0,0,0,0,3,"pghe"],
	["Greater Mana",11,0,0,0,0,0,"Restore 800 mana",3000,0,0,0,0,0,0,3,"pgma"],
	["Healing Potion",10,0,0,0,0,0,"Restore 500 HP",900,0,0,0,0,0,0,3,"phea"],
	["Mana Potion",11,0,0,0,0,0,"Restore 500 mana",900,0,0,0,0,0,0,3,"pman"],
	["Anti-magic Potion",11,0,0,0,0,0,"Resist spells for 15s",700,0,0,0,0,0,0,3,"pams"],
	["Invisibility Potion",11,0,0,0,0,0,"Hide for 8s",900,0,0,0,0,0,0,3,"pinv"],
	["Vampiric Potion",10,0,0,0,0,0,"15% life steal for 20s",900,0,0,0,0,0,0,3,"vamp"],
	["Healing Salve",35,0,0,0,0,0,"550 HP and 400 mana over 18s",1000,0,0,0,0,0,0,3,"hslv"],
	["Restoration",10,0,0,0,0,0,"Refill HP and mana",5000,0,0,0,0,0,0,3,"pres"],
	["Guardian Shard",12,0,0,0,0,0,"Summon a guardian",3000,0,0,0,0,0,0,3,"shar"],
	["Guardian Figurine",21,0,0,0,0,0,"Summon a guardian",3000,0,0,0,0,0,0,3,"fgdg"],
	["War Chant",30,0,0,0,0,0,"Battle hymn for 20s",2000,0,0,0,0,0,0,3,"scav"],
	["Belt of Giant Strength",8,65,0,0,0,0,"+65 Str",30000,0,0,0,0,0,0,0,"I014"],
	["Helm of Valor",28,40,40,0,0,0,"+40 Str  +40 Agi",0,0,0,0,0,0,0,0,"I016"],
	["Hood of Cunning",2,0,45,45,0,0,"+45 Agi  +45 Int",0,0,0,0,0,0,0,0,"I017"],
	["Gem of Pure Energy",29,0,0,0,0,85,"+85 damage",0,0,0,0,0,0,0,0,"I01B"],
	["Magic Gloves of DoLo",8,0,55,0,0,0,"+55 Agi",0,0,0,0,0,0,0,0,"I026"],
	["Longsword of Perfection",23,0,0,0,0,40,"+40 damage  +10% evade  15% triple strike",0,0,0,0,0,0,10,0,"I00K"],
	["Lion Mark Shield of Frost",3,0,0,0,25,0,"+25 armor  +10% evade",0,0,0,0,0,0,10,0,"I01W"],
	["Spiked Armor",22,0,0,0,30,0,"+30 armor",0,0,0,0,0,0,0,0,"I01J"],
	["Staff of Corruption",1,0,0,0,0,0,"Corrupt enemy armor",12000,0,0,0,0,0,0,0,"I010"],
	["Staff of Fire",13,0,0,0,0,0,"Use to deal 1500 damage",8000,0,0,0,0,0,0,0,"I02M"],
	["Token of Intelligence",29,0,0,50,0,0,"+50 Int",9000,0,0,0,0,0,0,0,"I02S"],
	["Token of Strength",29,40,0,0,0,0,"+40 Str",9000,0,0,0,0,0,0,0,"I02U"],
	["Medallion of Courage",4,12,12,12,0,0,"+12 Str  +12 Agi  +12 Int",8000,0,0,0,0,0,0,0,"I01D"]
]
const RARE = [
	98,
	99,
	100,
	101,
	102,
	103,
	104,
	105
]
const CAMPAIGN = [
	106,
	107,
	108,
	109,
	71
]
const GENERATE = [
	21,
	22,
	23,
	24,
	25,
	26,
	27,
	28,
	29,
	30,
	3,
	5,
	4,
	6,
	7,
	9,
	70,
	110
]
const LOOT = [
	[[-1,1],[3,1],[-2,4],[-3,4],[75,1],[76,1],[77,1],[74,4],[68,17],[4,1],[5,1],[6,5],[7,1],[70,1],[-1,57]],
	[[82,1],[83,2],[84,2],[85,4],[80,25],[-1,1],[27,2],[28,2],[38,12],[86,1],[87,8],[-1,40]],
	[[90,1],[88,14],[93,16],[89,17],[91,10],[92,22],[-1,20]],
	[[97,16],[80,49],[38,35]],
	[],
	[],
	[],
	[[81,26],[94,17],[95,13],[96,12],[-1,32]],
	[[6,7],[74,7],[77,1],[79,3],[75,1],[76,1],[78,1],[5,1],[4,1],[70,1],[7,1],[3,1],[68,26],[-1,48]]
]
const SPECIES = [
	["Dark Troll Warlord","troll",30,5250,265,20,300,1.3,120,"n035"],
	["Magnataur Destroyer","mammoth",50,10000,500,25,225,1.1,120,"nmgd"],
	["Giant Spider","spider",4,675,40,1,50,1.2,120,"nspg"],
	["Stormreaver Hermit","troll",50,8750,360,35,225,1.3,120,"nsth"],
	["Mud Golem","stone",2,650,40,1,50,1.2,120,"ngrk"],
	["Giant Skeleton","bone",25,3800,110,40,0,1.3,120,"nskg"],
	["Ogre Warrior","ogre",3,675,40,0,50,1.2,120,"nogr"],
	["Ogre Lord","ogre",10,1725,142,15,135,1.1,120,"nogl"],
	["Tuskarr Chieftain","mammoth",10,1700,135,15,135,1.1,120,"ntkc"],
	["Azure Drake","drake",15,3300,140,7,350,1.3,120,"nadr"],
	["Deeplord Revenant","bone",50,13000,500,34,225,1.1,120,"nlrv"],
	["Nerubian Warrior","spider",3,675,40,0,50,1.2,120,"nanw"],
	["Magnataur Reaver","mammoth",50,10000,500,25,225,1.2,120,"nmgr"],
	["Blue Dragonspawn","drake",50,11500,525,21,0,1.3,120,"nbdo"],
	["Overlord","ogre",50,8500,325,38,225,1.0,120,"nano"],
	["Dire Wolf","boar",50,8250,250,35,225,0.7,120,"nwld"],
	["Shade","bone",1,4500,9000,10,0,0.8,1000,"eshd"],
	["Burning Archer","bone",25,3000,200,10,0,1.3,120,"nskf"],
	["Doom Lord","drake",97,2000,600,1,7500,1.9,635,"Ubal"],
	["Beastmaster","mammoth",100,18000,5000,1,1500,1.8,120,"Orex"],
	["Plague Ward","snake",60,19000,20000,100,0,1.0,120,"nplg"]
]
const CAMP_SPOTS = [
	[0,-2366.8,9708.0,7,1],
	[1,-4470.3,6972.4,0,1],
	[0,-2480.4,9689.1,7,1],
	[1,-4514.0,6821.6,0,1],
	[1,-4287.5,6936.7,0,1],
	[2,-2748.5,-6327.4,2,1],
	[0,-2627.0,9672.7,7,1],
	[3,1304.9,9706.6,0,1],
	[2,-2839.9,-6281.4,2,1],
	[4,2806.6,-5830.1,2,1],
	[4,2874.5,-5946.3,2,1],
	[2,-2739.1,-6217.1,2,1],
	[5,4439.9,-9149.0,-1,0],
	[4,2771.0,-5918.7,2,1],
	[5,4672.0,-9410.8,-1,0],
	[5,4551.7,-9330.5,-1,0],
	[6,88.8,3155.7,2,1],
	[7,-3529.8,-6975.5,1,1],
	[7,-3706.2,-7228.5,1,1],
	[7,-3510.1,-7164.1,1,1],
	[8,2688.6,-7586.6,1,1],
	[8,2814.5,-7488.7,1,1],
	[8,2625.4,-7488.0,1,1],
	[1,5449.9,7246.1,0,1],
	[9,-1475.4,-7425.9,3,1],
	[3,1577.9,9613.9,0,1],
	[3,1484.1,9709.4,0,1],
	[9,792.6,-7636.8,3,1],
	[3,1407.4,9596.8,0,1],
	[1,5222.8,7274.9,0,1],
	[3,1642.1,9735.0,0,1],
	[8,2838.2,-7670.0,1,1],
	[10,5143.2,-6810.0,8,1],
	[10,5104.9,-6888.0,8,1],
	[10,5205.2,-6923.1,8,1],
	[1,6484.7,7203.1,0,1],
	[1,6642.3,7023.2,0,1],
	[1,6439.3,7017.2,0,1],
	[6,82.3,3277.4,2,1],
	[11,-27.7,-3597.7,2,1],
	[11,34.0,-3487.3,2,1],
	[12,-6945.8,9775.5,0,1],
	[12,-6509.9,9785.5,0,1],
	[12,-6649.9,9778.8,0,1],
	[12,-6813.6,9772.2,0,1],
	[12,-7091.6,9725.1,0,1],
	[13,-8377.4,9778.1,8,1],
	[13,-7912.1,9806.2,8,1],
	[13,-8152.6,9794.9,8,1],
	[14,-4876.5,9554.2,8,1],
	[14,-4773.6,9434.2,8,1],
	[14,-4660.7,9676.1,8,1],
	[14,-4698.7,9565.6,8,1],
	[14,-4874.7,9692.2,8,1],
	[15,2775.1,8091.4,0,1],
	[15,2901.6,7988.3,0,1],
	[15,2628.3,8037.7,0,1],
	[15,3057.2,8013.4,0,1],
	[15,2799.8,7965.9,0,1],
	[0,2768.3,9703.2,7,1],
	[0,2837.2,9610.9,7,1],
	[0,2882.0,9722.1,7,1],
	[0,2684.9,9602.2,7,1],
	[0,2621.7,9686.8,7,1],
	[9,6103.2,8314.5,3,1],
	[9,3504.9,-7250.8,3,1],
	[10,-4952.8,-7178.6,8,1],
	[10,-4914.5,-7100.7,8,1],
	[10,-4852.4,-7213.8,8,1],
	[1,5305.8,7436.6,0,1],
	[1,-3361.5,7453.8,0,1],
	[1,-3178.7,7418.1,0,1],
	[1,-3405.3,7303.1,0,1],
	[8,-1533.6,6931.5,1,1],
	[8,-1525.8,6843.2,1,1],
	[8,-1387.5,6961.5,1,1],
	[8,-1363.8,6780.1,1,1],
	[7,1909.8,6844.2,1,1],
	[16,-9545.7,-6367.8,-1,0],
	[16,-10445.3,-7593.6,-1,0],
	[5,4877.0,-9082.8,-1,0],
	[5,5259.3,-9033.0,-1,0],
	[17,4089.8,-9233.8,-1,0],
	[17,4099.8,-9365.2,-1,0],
	[17,5099.3,-9351.0,-1,0],
	[17,5112.2,-9251.0,-1,0],
	[5,4442.3,-9048.0,-1,0],
	[5,5411.8,-9392.7,-1,0],
	[5,5690.5,-9139.0,-1,0],
	[17,5718.6,-9341.6,-1,0],
	[17,5731.5,-9241.7,-1,0],
	[5,5164.3,-9034.2,-1,0],
	[5,5052.4,-9028.2,-1,0],
	[17,5539.3,-9361.4,-1,0],
	[17,5840.0,-9164.3,-1,0],
	[5,4565.5,-9089.9,-1,0],
	[5,4686.4,-8999.4,-1,0],
	[5,5184.5,-9420.4,-1,0],
	[17,5591.4,-9188.6,-1,0],
	[17,5577.3,-9123.9,-1,0],
	[15,-2535.1,8066.2,0,1],
	[15,-2661.6,8169.3,0,1],
	[3,-1323.6,9548.4,0,1],
	[3,-1153.2,9565.5,0,1],
	[15,-2636.9,8043.8,0,1],
	[3,-1089.0,9686.6,0,1],
	[15,-2808.4,8115.6,0,1],
	[3,-1247.0,9661.0,0,1],
	[15,-2379.5,8091.3,0,1],
	[3,-1426.1,9658.1,0,1],
	[0,-2563.9,9588.1,7,1],
	[9,-793.8,8483.8,3,1],
	[9,-5123.6,8241.8,3,1],
	[9,883.7,8524.3,3,1],
	[0,-2411.6,9596.8,7,1],
	[14,4875.6,9769.5,8,1],
	[14,4762.6,9527.6,8,1],
	[14,4661.5,9785.6,8,1],
	[14,4837.5,9659.0,8,1],
	[14,4659.7,9647.6,8,1],
	[13,8265.1,9708.9,8,1],
	[13,8024.6,9697.6,8,1],
	[13,7799.7,9680.8,8,1],
	[12,6440.4,9786.6,0,1],
	[12,6736.2,9789.9,0,1],
	[12,6572.5,9783.2,0,1],
	[12,6876.2,9796.5,0,1],
	[12,6294.5,9736.2,0,1],
	[18,18.8,9820.7,-1,1],
	[16,-9425.7,-7542.6,-1,0],
	[19,-10226.1,-9187.2,-1,0],
	[16,-11463.7,-7572.0,-1,0],
	[16,-10460.1,-6333.0,-1,0],
	[16,-11440.1,-6380.3,-1,0],
	[7,1713.7,6779.8,1,1],
	[7,1890.2,7032.8,1,1],
	[20,-10141.4,-5556.7,-1,0]
]
const GATES = [
	0,
	10,
	15,
	20,
	25,
	30,
	45,
	55,
	70,
	85,
	100,
	110
]
const WAVES = [
	[["Footman",3,420,17,5,50,1.3,248,150,"hfoo"],["Footman",3,420,17,5,50,1.3,248,150,"hfoo"],["Swordsman",6,1000,55,3,125,1.3,250,150,"h01K"],["Swordsman",6,1000,55,3,125,1.3,250,150,"h01K"],["Knight",8,1750,100,0,150,1.3,250,150,"hkni"],["Knight",8,1750,100,0,150,1.3,250,150,"hkni"],["Veteran",9,2850,170,5,200,1.3,250,150,"n01V"],["Veteran",9,2850,170,5,200,1.3,250,150,"n01V"],["Druid of the Claw",7,4500,285,10,200,1.3,250,150,"edoc"],["Druid of the Claw",7,4500,285,10,200,1.3,250,150,"edoc"],["Mountain Giant",8,5250,600,15,300,1.7,280,150,"emtg"],["Mountain Giant",8,5250,600,15,300,1.7,280,150,"emtg"]],
	[[],["Archer",4,375,40,0,75,1.3,250,500,"earc"],["Archer",4,375,40,0,75,1.3,250,500,"earc"],["Rifleman",4,1050,64,1,85,1.3,250,600,"hrif"],["Rifleman",4,1050,64,1,85,1.3,250,600,"hrif"],["Priest",6,1400,150,2,175,1.3,250,500,"nhea"],["Priest",6,1400,150,2,175,1.3,250,500,"nhea"],["Priest",6,1400,150,2,175,1.3,250,500,"nhea"],["Priest",6,1400,150,2,175,1.3,250,500,"nhea"],["Dryad",8,3000,290,10,200,1.3,250,500,"edry"],["Dryad",8,3000,290,10,200,1.3,250,500,"edry"],["Hippogryph Rider",8,3250,575,15,300,1.2,250,500,"ehpr"]],
	[["Ghoul",3,420,17,5,50,1.3,250,150,"ugho"],["Ghoul",3,420,17,5,50,1.3,250,150,"ugho"],["Grunt",6,1000,55,3,125,1.3,250,150,"ogru"],["Grunt",6,1000,55,3,125,1.3,250,150,"ogru"],["Chaos Grunt",7,1750,100,5,150,1.3,250,150,"nchg"],["Chaos Grunt",7,1750,100,5,150,1.3,250,150,"nchg"],["Tauren",8,2850,174,5,200,1.3,250,150,"otau"],["Tauren",8,2850,174,5,200,1.3,250,150,"otau"],["Raider",7,4500,285,10,200,1.25,250,150,"orai"],["Raider",7,4500,285,10,200,1.25,250,150,"orai"],["uabo",8,5250,600,15,300,1.7,280,150,"uabo"],["uabo",8,5250,600,15,300,1.7,280,150,"uabo"]],
	[[],["Headhunter",4,375,40,0,75,1.3,240,500,"ohun"],["Headhunter",4,375,40,0,75,1.3,240,500,"ohun"],["Crypt Fiend",5,1050,70,1,85,1.3,250,600,"ucry"],["Crypt Fiend",5,1050,70,1,85,1.3,250,600,"ucry"],["Obsidian Statue",7,1400,150,2,145,1.3,250,500,"otbk"],["Obsidian Statue",7,1400,150,2,145,1.3,250,500,"otbk"],["Obsidian Statue",7,1400,150,2,145,1.3,250,500,"otbk"],["Obsidian Statue",7,1400,150,2,145,1.3,250,500,"otbk"],["Shaman",8,3000,263,10,200,1.75,240,500,"oshm"],["Shaman",8,3000,263,10,200,1.75,240,500,"oshm"],["Wind Rider",8,3250,575,15,300,1.2,240,400,"owyv"]]
]
const HOME = [Vector2(-3584,-64),Vector2(3712,0)]
const SPAWN = [Vector2(-7360,16),Vector2(7312,16)]
const MAIN = [2,2,0,0,0,0,0]
const REACH = [550,600,140,150,180,150,390]
const Router = preload("res://scripts/nav.gd")
var nav = Router.new()
var towers = []
var drops = []
var missiles = []
var routes = []
var defenses = [[],[]]
var tower_clock = 0.0
var wave_clock = 0.0
var hover_id = 0
# Teams 0 and 1 are the player and the bot. Team 2 is the jungle.
var selected = 0
var heroes = []
var cores = []
var camps = []
var minions = []
var strikes = []
var visuals = []
var sounds = []
var elapsed = 0.0
var next_wave = 0.0
var winner = -1
var wave_count = 0
var ai_timer = 0.0
var rng = RandomNumberGenerator.new()
var elite_respawn = 48.0
var wave_interval = 45.0
var rival_enabled = true
var rival_strength = 1.0
var notice = ""
var notice_time = 0.0
var notice_color = GOLD
var move_vector = Vector2.ZERO
# Every unit gets a permanent id number when it is made. Orders and saved
# references use ids, so a future server and its clients can agree on which
# unit is which without relying on list positions.
var next_id = 0
var team_size = 1
var bots = true
# Every hero starts carrying these. Tests that need an empty bag pass [].
const START_ITEMS = ["I01D","stel"]
var start_items = START_ITEMS
var player_id = 0
var stats = {"hunts":0, "attempts":0, "boss_time":0.0, "misses":0, "steals":0, "kills":0, "deaths":0}

func _init(options = {}):
	selected = options.get("selected",0)
	elite_respawn = options.get("elite_respawn", 48.0)
	wave_interval = options.get("wave_interval", 45.0)
	rival_enabled = options.get("rival_enabled", true)
	rival_strength = options.get("rival_strength", 1.0)
	if options.get("seed", 0) != 0:
		rng.seed = options.seed
	else:
		rng.randomize()
	team_size = clampi(options.get("team_size",1),1,5)
	bots = options.get("bots",true)
	start_items = options.get("start_items",START_ITEMS)
	for team in 2:
		for seat in team_size:
			add_hero(team,seat)
		var castle=unit("core",team,HOME[team],60000,300)
		castle.merge({"armor":45,"reach":830,"title":"Keep"},true)
		cores.append(castle)
		defenses[team].append(castle)
	player_id=heroes[0].id
	if not rival_enabled:
		for h in team_heroes(1):
			h.hp=0
			h.respawn=INF
	for row in FORTS:
		var quality=row[2]
		var tower=unit("tower",row[0],row[1],[4875,8400,4000,5200][quality],[225,1100,700,700][quality])
		tower.merge({"armor":[20,25,40,30][quality],"title":["Guard Tower","Arcane Tower","Cannon Tower","Siege Tower"][quality],"bounty":[750,1800,850,1150][quality],"experience":165},true)
		tower.reach=[850,950,850,850][quality]
		tower.quality=quality
		towers.append(tower)
		defenses[row[0]].append(tower)
	for row in STORES:
		var stall=unit("shop",row[1],Vector2(row[2],row[3]),1,0)
		stall.merge({"vendor":row[0],"title":VENDORS[row[0]]},true)
		stores.append(stall)
	for row in CAMP_SPOTS:
		var spec=SPECIES[row[0]]
		var c=unit(spec[1],2,Vector2(row[1],row[2]),spec[3],spec[4])
		var chance_table=[42,59,80,100,0,0,0,68,52]
		var special_area=row[1]>=3744 and row[1]<=8064 and row[2]<=-8128
		c.merge({"tier":spec[2],"title":spec[0],"armor":spec[5],"bounty":spec[6],"interval":spec[7],"reach":spec[8],"code":spec[9],"table":row[3],"odds":chance_table[row[3]] if row[3]>=0 else 0,"experience":3000 if special_area else 0,"accessible":row[4]==1,"elite":spec[2]>=30,"special":2.6,"engaged":false,"first":-1},true)
		camps.append(c)
	for team in 2:
		var side=1 if team==0 else -1
		for upper in [-1,1]:
			var start=nav.snap(Vector2(-side*5700,upper*265))
			var mid=nav.snap(Vector2(0,upper*670))
			var end=nav.snap(HOME[1-team]+Vector2(side*290,0))
			routes.append([start]+nav.route(start,mid)+nav.route(mid,end))
	hero_sight=options.get("hero_sight",1800)
	dawn=6.0+rng.randi_range(0,59)/60.0
	update_sight()

# Seat 0 on team 0 is the hero on this computer. With bots off, every seat is
# a human hero that only moves when an order names it, which is how a future
# server will run real players. Bots are a demo and test tool.
# Each team has one hero: Brass Deacon for the Alliance, Chieftain for the Horde.
# The selected option only exists so tests can still try the four hidden heroes.
func add_hero(team,seat):
	var bot=bots and (team!=0 or seat>0)
	var start=SPAWN[team] if seat==0 else nav.snap(SPAWN[team]+Vector2(0,[0,-150,150,-300,300][seat]))
	var h = unit("hero", team, start, HERO_HP, HERO_DAMAGE)
	var choice = selected if team==0 and seat==0 else TEAM_HEROES[team]
	h.merge({"seat":seat,"bot":bot,"choice":choice,"spell":0.0,"cast_time":0.0,"rage":0.0,"reborn":false,"gift":"","goal":h.pos, "focus":null, "chase":false, "burst":0.0, "blink":0.0,
		"hide":0, "moss":0, "shard":0, "hearts":0,
		"channel":0.0, "port":null, "port_id":-1, "tele_cd":0.0, "queued":-1, "cast_target":null, "cast_point":h.pos, "cast_item":-1, "patrol":[], "immune":0.0, "crowns":0, "fangs":0, "hits":0,
		"retreat":false, "walking":false, "clears":0, "facing":1 if team==0 else -1},true)
	heroes.append(h)
	h.merge({"slots":[-1,-1,-1,-1,-1,-1],"tier":1,"xp":0,"gold":3000,"armor":0,"mana":0.0,"max_mana":1,"strength":0,"agility":0,"intellect":0,"speed":0,"reach":REACH[choice],"interval":1.0,"route":[],"next":0,"heading":Vector2(1 if team==0 else -1,0),"refresh":0.0,"aim":h.pos,"attack_move":false,"hold":false,"wants":null},true)
	h.merge({"ranks":[0,0,0,0,0] if not bot else [1,0,0,0,0],"points":1,"perm":[0,0,0,0,0,0,0,0,0,0,0],"title":NAMES[choice],"bounty":2350,"item_cd":0.0,"vamp":0.0,"ward":0.0,"salve":0.0,"block":0.0,"burn":0.0},true)
	for i in start_items.size():
		h.slots[i]=ID[start_items[i]]
	derive(h)
	h.hp=h.max_hp
	h.mana=h.max_mana
	return h

# Each row maps the map's Z X C V bindings to the hero's internal skills.
const KEYS=["Z","X","C","V","B"]
const ROWS=[[1,0,2,3],[0,2,1,3],[0,2,1,3],[0,2,1,3],[2,1,0,3],[0,2,1,3]]
const SPELL_RANGE=[[850,0,700,900],[725,0,1000,1100],[800,0,280,650],[950,0,425,1000],[850,0,1025,750],[900,0,0,0]]
const TELEPORT_ITEMS=["stel","I03U","I047"]
const TELEPORT_TIME=4.0
# The original map: 4 second channel, 15 second cooldown.
const TELEPORT_CD=15.0
# Missile speeds in units per second from the original map. Ranged heroes use
# 900, Demonic (arcane) towers 700 and other towers about 1800.
const HERO_MISSILE=900.0
const FogGrid=preload("res://scripts/fog.gd")
var fog=FogGrid.new()
var sight_clock=0.0
var pending=-1
var aimed_item=-1
var camera_jump=false

# Day and night follow Warcraft 3: a full day lasts 8 minutes, day runs from
# 6:00 to 18:00, and the original map starts each match between 6:00 and 7:00.
const DAY_LENGTH=480.0
var dawn=6.0

func hour():
	return fmod(dawn+elapsed*24.0/DAY_LENGTH,24.0)

func is_night():
	var t=hour()
	return t<6.0 or t>=18.0

# Sight radius by kind, [day, night], from the original map and stock Warcraft 3.
# Heroes see 1800 day and night. hero_sight can lower it for testing.
const SIGHT={"hero":[1800,1800],"minion":[1400,800],"escort":[1400,800],"tower":[1600,900],"core":[900,900],"shop":[620,620]}
var hero_sight=1800

func sight_of(u):
	if u.kind=="hero":
		return hero_sight
	return SIGHT[u.kind][1 if is_night() else 0]

func update_sight():
	var count=0
	for u in defenses[0]:
		if living(u):
			count+=1
	if fog.begin(count+(1000 if is_night() else 0)):
		for u in defenses[0]+stores:
			if u.team==0 and living(u):
				fog.reveal(u.pos,sight_of(u))
		fog.freeze()
	for ally in team_heroes(0):
		if living(ally):
			fog.reveal(ally.pos,sight_of(ally))
	for m in minions:
		if m.team==0 and m.delay<=0 and living(m):
			fog.reveal(m.pos,sight_of(m))
	if inspected!=null and not visible_unit(inspected):
		close_panel()
	var h=player_hero()
	if living(h.focus) and not visible_unit(h.focus):
		var last=h.aim
		command(h,last)
	if h.wants!=null and not lit(h.wants.pos):
		h.wants=null

func lit(p):
	return fog.sample(p)<100

func visible_unit(u):
	return living(u) and u.delay<=0 and (u.team==0 or lit(u.pos))

func skill_key(h,i):
	if i==4:
		return "B"
	for j in 4:
		if ROWS[h.choice][j]==i:
			return KEYS[j]
	return ""

func passive(h,i):
	return i==1 or (i==3 and h.choice==5)

func cooldown(h,i):
	if i==4:
		return h.tele_cd
	if i>4:
		return h.item_cd
	return [h.burst,0,h.blink,h.spell][i]

func cast_range(h,i):
	if i>=4:
		return [0,1000,750][i-4]
	return SPELL_RANGE[h.choice][i]

func cast_name(h,i):
	if i>=4:
		return ITEMS[aimed_item][0] if aimed_item>=0 else "Item"
	return TALENTS[h.choice][i]

func prompt(h,i):
	if i==4:
		return "Select an allied troop, tower or keep"
	if i==5:
		return "Select a destination"
	if i==2 and h.choice==0:
		return "Select an ally to heal or a weakened enemy"
	if i==3 and h.choice==0:
		return "Select an area"
	if i==3 and h.choice==4:
		return "Select an enemy troop"
	if (i==2 and h.choice==4) or (i==3 and h.choice in [2,3]):
		return "Select a unit or ground"
	if i==0 and h.choice==2:
		return "Select a living ally or enemy"
	return "Select an enemy"

func cancel_aim():
	pending=-1
	aimed_item=-1

func begin_cast(i,item=-1):
	var h=player_hero()
	if not living(h):
		return false
	if i<4 and (h.ranks[i]==0 or passive(h,i)):
		return false
	if i<4 and h.silence>0:
		tell("Silenced",LILAC)
		return false
	cancel_aim()
	if h.channel>0:
		tell("Teleporting    •    Stop to cancel",GOLD)
		return false
	if cooldown(h,i)>0:
		tell("Ready in "+str(ceili(cooldown(h,i)))+"s",GOLD)
		return false
	if i<4 and h.mana<ability_cost(h,i):
		tell("Not enough mana",LILAC)
		return false
	close_panel()
	if h.queued>=0:
		halt(h)
	notice_time=0
	if i<4 and cast_range(h,i)==0:
		order("cast",{"skill":i})
		return true
	pending=i
	aimed_item=item
	return true

func valid_port(u,team=0):
	return living(u) and u.delay<=0 and u.team==team and u.kind in ["minion","escort","tower","core"]

func target_ok(h,i,u):
	if i==4:
		return valid_port(u,h.team)
	if i==5:
		return true
	if (i==3 and h.choice in [0,2,3]) or (i==2 and h.choice==4):
		return true
	if not visible_unit(u) or u.kind=="shop" or (u.team==2 and not u.accessible):
		return false
	if (i==0 and h.choice==2) or (i==2 and h.choice==0):
		return u.kind not in ["tower","core"] and (u!=h or h.choice==0)
	if u.team==h.team:
		return false
	if i==3 and h.choice==4:
		return u.kind=="minion"
	if u.kind in ["tower","core"]:
		return i==0 and h.choice==0
	return true

func choose_target(p,u):
	var h=player_hero()
	var i=pending
	if i<0 or not living(h):
		return false
	if not target_ok(h,i,u):
		tell(prompt(h,i),RED)
		return false
	if i>=4 and (aimed_item not in h.slots or aimed_item<0):
		cancel_aim()
		return false
	var item=aimed_item
	cancel_aim()
	notice_time=0
	return order("cast",{"skill":i,"target":u.id if u!=null else 0,"to":p,"item":item})

# The match side of a cast order. It checks the target again because a remote
# player's order cannot be trusted.
func cast_at(h,i,u,p,item):
	if not living(h) or h.channel>0 or i<0 or i>6:
		return false
	if i<4 and (h.ranks[i]==0 or passive(h,i) or h.silence>0):
		return false
	if i<4 and cast_range(h,i)==0:
		skill_cast(h,i)
		return true
	if not target_ok(h,i,u):
		return false
	if i>=4 and (item not in h.slots or item<0):
		return false
	if i==4:
		halt(h)
		h.port=u
		h.port_id=item
		h.channel=TELEPORT_TIME
		fx("ring",u.pos,Vector2(145,0),LILAC,0.55)
		return true
	if i==5:
		blink(h,p-h.pos,true)
		return true
	var end=u.pos if u!=null else p
	if (i==3 and h.choice in [0,2,3]) or (i==2 and h.choice==4):
		u=null
	command(h,end)
	h.queued=i
	h.cast_target=u
	h.cast_point=end
	h.cast_item=item
	approach_cast(h,0.0)
	return true

func approach_cast(h,dt):
	var i=h.queued
	var target=h.cast_target
	if not target_ok(h,i,target) or (i>=4 and h.cast_item not in h.slots):
		halt(h)
		tell("Target lost",RED)
		return
	var dest=target.pos if target!=null else h.cast_point
	if h.pos.distance_to(dest)>cast_range(h,i):
		if h.refresh<=0 and (dest.distance_to(h.goal)>70 or h.next>=h.route.size()):
			h.route=nav.route(h.pos,dest)
			h.next=0
			h.goal=dest
			h.refresh=0.25
		h.walking=follow(h,h.speed,dt)
		if not h.walking and h.pos.distance_to(dest)>cast_range(h,i):
			halt(h)
			tell("Target is unreachable",RED)
		return
	h.queued=-1
	h.cast_target=null
	h.route=[]
	h.heading=(dest-h.pos).normalized()
	if i==0:
		burst(h,target)
	elif i==6:
		hit(h,target,1500,true)
		h.item_cd=45
	else:
		skill_cast(h,i,target,dest)
	if living(target) and target.team!=h.team:
		command(h,target.pos,target)

func port_step(h,dt):
	if not valid_port(h.port,h.team) or h.port_id not in h.slots:
		halt(h)
		tell("Teleport interrupted    •    Target or staff lost",RED)
		return
	h.channel=maxf(0,h.channel-dt)
	if h.channel>0.00001:
		return
	var anchor=h.port.pos
	var dest=nav.snap(anchor+Vector2(-112,115))
	if dest.distance_to(anchor)>400:
		dest=nav.snap(anchor)
	if dest.distance_to(anchor)>400:
		halt(h)
		tell("No landing space",RED)
		return
	fx("prize",h.pos,h.pos,LILAC,0.65)
	h.pos=dest
	halt(h)
	h.tele_cd=TELEPORT_CD
	camera_jump=true
	sight_clock=0
	fx("prize",dest,dest,TEAL,0.6)
	fx("ring",dest,Vector2(200,0),LILAC,0.46)
	sounds.append("blink")

func unit(kind, team, pos, hp, damage):
	next_id+=1
	return {"id":next_id, "kind":kind, "team":team, "pos":pos, "hp":float(hp), "max_hp":float(hp),
		"power":damage, "tier":1,"bounty":0,"experience":0,"armor":0,"delay":0.0,"interval":1.08,"corrupt":0.0,"speed":0,"reach":0, "attack":0.0, "flash":0.0, "idle":10.0, "respawn":0.0, "swing":0.0, "acid":0.0, "stun":0.0, "silence":0.0, "censure":0.0}


# The hero this computer controls. Never assume it is heroes[0].
func player_hero():
	for h in heroes:
		if h.id==player_id:
			return h
	return null

func is_player(u):
	return u!=null and u.kind=="hero" and u.id==player_id

func team_heroes(team):
	var result=[]
	for h in heroes:
		if h.team==team:
			result.append(h)
	return result

func enemy_heroes(team):
	var result=[]
	for h in heroes:
		if h.team!=team and h.team<2:
			result.append(h)
	return result

func team_clears(team):
	var total=0
	for h in team_heroes(team):
		total+=h.clears
	return total

func team_tier(team):
	var best=1
	for h in team_heroes(team):
		best=max(best,h.tier)
	return best

# An allied hero whose aura reaches this troop, or null.
func aura_source(m):
	for h in team_heroes(m.team):
		if living(h) and h.aura and distance(m,h)<=900:
			return h
	return null

func find_unit(id):
	if id<=0:
		return null
	for u in heroes+minions+camps+towers+cores+stores:
		if u.id==id:
			return u
	return null

func find_drop(id):
	for d in drops:
		if d.id==id and d.life>0:
			return d
	return null

func team_color(team):
	return TEAL if team == 0 else RED

func living(u):
	return u != null and u.hp > 0

func distance(a,b):
	return a.pos.distance_to(b.pos)

func bounded(p):
	return nav.snap(p)

func tell(message, color = GOLD):
	notice = message
	notice_color = color
	notice_time = 3.6

func fx(kind, p, q, color, life = 0.3, label = ""):
	visuals.append({"kind":kind,"p":p,"q":q,"color":color,"life":life,"total":life,"label":label})

func heal(u, amount):
	u.hp = min(u.max_hp, u.hp + amount)

# Primary, passive, utility, ultimate and attribute training. See ROWS for the command card.
const TALENTS=[
	["Censure","Litany of Haste","Last Rites","Bell of Judgment","Intelligence"],
	["Frost Nova","Brilliance Aura","Breath of Frost","Frost Wave","Intelligence"],
	["Holy Light","Steadfast Presence","Crusader Strike","Call to Arms","Strength"],
	["Carrion Swarm","Vampiric Aura","Sleep","Inferno","Strength"],
	["Acid Bomb","Chemical Rage","Healing Spray","Transmute","Strength"],
	["Shockwave","Endurance Aura","War Stomp","Reincarnation","Strength"]]
const DETAILS=[
	["Burn a sigil on an area. Marked enemies take 20% more damage from your side for 4s.","Nearby allies run and attack faster.","Heal an ally, or strike an enemy for 2.5x damage below 30% health.","Toll a bell over a wide area: damage, stun and silence."],
	["Chill enemies around the target.","Restore nearby allies' mana.","Freeze enemies near the selected target.","Stun enemies near the selected unit."],
	["Heal an ally or strike an enemy.","Nearby allies gain armor.","Smite your target for extra damage.","Summon two guards at the selected point."],
	["Drain life from enemies in an area.","Nearby melee attacks restore health.","Delay the target's next attack.","Summon a powerful siege escort."],
	["Weaken the target's defenses.","Your attacks become faster.","Heal allies around the selected point.","Convert a selected enemy troop into gold."],
	["Deal heavy area damage.","Nearby allies run and attack faster.","Stun nearby enemies.","Return to life when defeated."]]
var stores=[]
var inspected=null
var mode=0
var vendor=0
var income_time=0.0

func required(h,i):
	return (h.ranks[i]+1)*10 if i==3 else 1+h.ranks[i]*2

func learn(h,i):
	if h.bot or i<0 or i>4 or h.points<=0:
		return false
	if h.ranks[i]>=(4 if i==3 and h.choice==4 else (3 if i==3 else 20)):
		tell("Maximum rank reached",GOLD)
		return false
	if h.tier<required(h,i):
		tell("Requires hero level "+str(required(h,i)),RED)
		return false
	h.points-=1
	h.ranks[i]+=1
	derive(h)
	fx("prize",h.pos,h.pos,TONES[h.choice],0.44)
	sounds.append("loot")
	tell(TALENTS[h.choice][i]+"    •    Rank "+str(h.ranks[i]),GOLD)
	if h.points==0:
		mode=0
	return true

func trained(h,i):
	if h.ranks[i]>0 or h.bot:
		return true
	if not is_player(h):
		return false
	mode=2
	inspected=null
	tell("Learn "+TALENTS[h.choice][i]+" first    •    O opens skills",GOLD)
	return false

func owns(h,key):
	return ID[key] in h.slots

func derive(h):
	var v=ATTR[h.choice]
	var growth=GROWTH[h.choice]
	var lv=h.tier-1
	var primary=MAIN[h.choice]
	var b=h.perm.duplicate()
	b[primary]+=4*h.ranks[4]
	for i in h.slots:
		if i<0:
			continue
		var d=ITEMS[i]
		for k in 5:
			b[k]+=d[k+2]
		for k in range(5,10):
			b[k]+=d[k+4]
		b[10]=maxf(b[10],d[14])
	h.strength=v[0]+floori(lv*growth[0])+b[0]
	h.agility=v[1]+floori(lv*growth[1])+b[1]
	h.intellect=v[2]+floori(lv*growth[2])+b[2]
	var rank=h.ranks[1]
	h.aura=rank>0 or owns(h,"I01R") or owns(h,"I00Y") or owns(h,"I00R")
	h.haste=0.0
	h.stride=0.0
	h.aura_damage=0.0
	h.aura_armor=0
	h.drain=0.0
	h.mind=0
	if rank>0:
		if h.choice in [0,5]:
			h.stride=ENDURANCE[rank-1][0]
			h.haste=ENDURANCE[rank-1][1]
		elif h.choice==2:
			h.aura_armor=2*rank
		elif h.choice==3:
			h.drain=0.08+0.02*rank
		elif h.choice==1:
			h.mind=rank*3
		elif h.choice==4:
			b[7]+=15*rank
	if owns(h,"I00R"):
		h.stride=maxf(h.stride,0.25)
		h.haste=maxf(h.haste,0.75)
	if owns(h,"I00Y"):
		h.aura_damage=0.55
	if owns(h,"I01R"):
		h.aura_damage=0.85
		h.haste=maxf(h.haste,1.0)
		h.stride=maxf(h.stride,0.3)
		h.aura_armor+=20
	var old=h.max_hp
	h.max_hp=100+h.strength*25+b[5]
	h.hp=minf(h.max_hp,h.max_hp*h.hp/old) if h.hp>0 else 0
	h.armor=b[3]-2+roundi(0.3*h.agility)+h.aura_armor
	h.max_mana=1+h.intellect*15+b[6]
	h.mana=minf(h.max_mana,h.mana)
	h.speed=min(522,roundi(BAT[h.choice][2]*(1+h.stride)))
	h.power=roundi((BAT[h.choice][0]+[h.strength,h.agility,h.intellect][primary]+b[4])*(1+h.aura_damage))
	h.interval=BAT[h.choice][1]/minf(5.0,1+h.agility*0.016+b[7]*0.01+h.haste)
	h.regen=0.5+h.strength*0.05+b[8]
	h.mregen=(3.0+h.intellect*0.05+h.mind)*(1+b[9]*0.01)
	h.evade=b[10]

func xp_gain(h,amount):
	if not living(h) or amount<=0:
		return
	h.xp+=amount
	var before=h.tier
	for i in 200:
		if h.tier>=10000 or h.xp<need(h):
			break
		h.xp-=need(h)
		h.tier+=1
		h.points+=1
	if before!=h.tier:
		var old=h.max_mana
		derive(h)
		h.mana+=h.max_mana-old
		fx("prize",h.pos,h.pos,GOLD,0.8)
		fx("number",h.pos+Vector2(0,-195),Vector2.ZERO,GOLD,1.45,"Level "+str(h.tier))
		if is_player(h):
			tell("Level "+str(h.tier)+"    •    O to learn a skill",GOLD)
			sounds.append("prize")

func need(h):
	return 100*(h.tier+1)

func troop_xp(level):
	return roundi((15.0+2.5*level*level+7.5*level)*6.6)

func reward(source,victim):
	if source.team>1:
		return
	for h in team_heroes(source.team):
		reward_hero(source,victim,h)

# The killing hero takes the gold. Allied heroes nearby share the experience.
func reward_hero(source,victim,h):
	if not living(h):
		return
	var payout=victim.bounty if source.kind=="hero" and source.id==h.id else 0
	if payout>0:
		h.gold+=payout
		if h.team==0:
			fx("number",victim.pos+Vector2(0,-62),Vector2.ZERO,GOLD,1.42,"+"+str(payout)+" gold")
	var xp=victim.experience
	if victim.kind=="hero":
		xp=roundi((100+10*(victim.tier-1))*6.6)
	if xp>0 and (distance(h,victim)<=1400 or (victim.team==2 and source.kind=="hero" and source.id==h.id)):
		xp_gain(h,xp)
		if h.team==0:
			fx("number",victim.pos+Vector2(0,-118),Vector2.ZERO,LILAC,1.33,"+"+str(xp)+" XP")

func aura_on(m):
	return aura_source(m)!=null

func select(p,zoom):
	mode=0
	inspected=inspect_at(p,zoom)
	if inspected!=null and inspected.kind=="shop":
		vendor=inspected.vendor
		mode=1

func inspect_at(p,zoom):
	var best=INF
	var result=null
	for u in heroes+minions+camps+stores+towers+cores:
		if not visible_unit(u):
			continue
		var r=43
		var tall=72
		if u.kind=="shop":
			r=126
			tall=181
		elif u.kind in ["core","tower"]:
			r=108
			tall=255
		elif u.kind=="hero":
			r=73
			tall=131
		elif u.team==2:
			r=80 if u.elite else 64
			tall=117 if u.elite else 88
		var dx=abs(p.x-u.pos.x)
		var dy=(p.y-u.pos.y)*0.8
		if dx>maxf(r,14/zoom) or dy>maxf(28,8/zoom) or dy< -tall:
			continue
		var score=dx+abs(dy+tall*0.37)
		if is_player(u):
			score+=24
		if score<best:
			result=u
			best=score
	return result

func close_panel():
	mode=0
	inspected=null

func open_store(i):
	vendor=i
	mode=1
	inspected=stores[i]

func recipe_for(id):
	for row in RECIPES:
		if id in row[1] and ITEMS[id][15]==2:
			return row
	return []

func merchant_for(id):
	for k in 6:
		if id in STOCK[k]:
			return VENDORS[k]
	return "Jungle"

func put(h,id):
	var d=ITEMS[id]
	var k=d[16]
	if d[15]==1:
		if k=="I023" or k=="I024":
			h.gold+=1000 if k=="I023" else 2000
		elif k=="manh":
			h.perm[5]+=50
		elif k=="tpow" or k=="I03I":
			for i in 3:
				h.perm[i]+=4 if k=="tpow" else 15
		elif k in ["I02D","I00J"]:
			h.perm[2]+=35 if k=="I02D" else 4
		elif k in ["I02E","I00I"]:
			h.perm[1]+=24 if k=="I02E" else 4
		elif k=="I02F":
			h.perm[4]+=50
		else:
			h.perm[0]+=20 if k=="I02B" else (30 if k=="I038" else 4)
		derive(h)
		return true
	for row in RECIPES:
		if id not in row[1]:
			continue
		var ok=true
		for part in row[1]:
			if part!=id and part not in h.slots:
				ok=false
		if ok:
			var target=-1
			for part in row[1]:
				if part!=id:
					target=slot_of(h,part)
					h.slots[target]=-1
			h.slots[target]=row[0]
			derive(h)
			fx("prize",h.pos,h.pos,GOLD,0.85)
			if is_player(h):
				tell("Forged    •    "+ITEMS[row[0]][0],GOLD)
				sounds.append("prize")
			return true
	var slot=slot_of(h,-1)
	if slot<0 and h.bot:
		slot=0
	if slot<0:
		tell("Inventory full    •    Drop or sell an item first",RED)
		return false
	h.slots[slot]=id
	derive(h)
	return true

func store_ready():
	var h=player_hero()
	return living(h) and inspected!=null and inspected.kind=="shop" and inspected.team==h.team and distance(h,inspected)<=1200

func trade(id):
	if mode!=1 or id not in STOCK[vendor] or not store_ready():
		tell("Move closer to a friendly shop",RED)
		return false
	return order("buy",{"item":id,"shop":inspected.id})

func near_shop(h,shop):
	return living(h) and shop!=null and shop.kind=="shop" and shop.team==h.team and distance(h,shop)<=1200

func buy(h,id,shop):
	if not near_shop(h,shop) or id not in STOCK[shop.vendor]:
		tell("Move closer to a friendly shop",RED)
		return false
	var price=ITEMS[id][8]
	if h.gold<price:
		tell("Need "+str(price-h.gold)+" more gold",RED)
		return false
	tell("Purchased    •    "+ITEMS[id][0],GOLD)
	if not put(h,id):
		return false
	h.gold-=price
	sounds.append("loot")
	return true

func sell(slot):
	var h=player_hero()
	if slot<0 or slot>=6 or h.slots[slot]<0 or not store_ready():
		tell("Move near a friendly shop to sell",RED)
		return
	order("sell",{"slot":slot,"shop":inspected.id})

func sell_slot(h,slot,shop):
	if slot<0 or slot>=6 or h.slots[slot]<0 or not near_shop(h,shop):
		tell("Move near a friendly shop to sell",RED)
		return
	var d=ITEMS[h.slots[slot]]
	var refund=floori(d[8]*0.5)
	if refund==0:
		tell("No resale value    •    Drop outside the shop",RED)
		return
	cancel_aim()
	h.gold+=refund
	h.slots[slot]=-1
	derive(h)
	tell("Sold "+d[0]+"    +"+str(refund)+" gold",GOLD)
	sounds.append("loot")

func spend(h,amount):
	if h.mana<amount:
		if is_player(h):
			tell("Not enough mana",LILAC)
		return false
	h.mana-=amount
	return true

func ground_item(p,id):
	var place=nav.snap(p)
	for i in range(12):
		var close=false
		for d in drops:
			if place.distance_to(d.pos)<150:
				close=true
		if not close:
			break
		place=nav.snap(p+Vector2.from_angle(i*2.4)*(185+26*i))
	next_id+=1
	var d={"id":next_id,"pos":place,"item":id,"life":160.0}
	drops.append(d)
	return d

func slot_of(h,id):
	for i in 6:
		if h.slots[i]==id:
			return i
	return -1

func collect(h,d):
	if d==null or d.life<=0 or not living(h) or distance(h,d)>180:
		return false
	if is_player(h):
		tell("Picked up    •    "+ITEMS[d.item][0],GOLD)
	if not put(h,d.item):
		return false
	d.life=0
	if is_player(h):
		sounds.append("loot")
	return true

func inventory(slot,drop):
	order("item",{"slot":slot,"drop":drop})

func use_slot(h,slot,drop):
	if not living(h) or slot<0 or slot>=6 or h.slots[slot]<0:
		return
	if h.channel>0 and not drop:
		tell("Teleporting    •    Stop to cancel",GOLD)
		return
	var id=h.slots[slot]
	var d=ITEMS[id]
	var k=d[16]
	cancel_aim()
	if drop:
		ground_item(h.pos+Vector2(134,134),id)
		tell("Dropped "+d[0])
	elif d[15]==3:
		if k in ["I042","hslv"]:
			h.salve=18
		elif k in ["I041","I01Z","pgma","pman"]:
			h.mana=minf(h.max_mana,h.mana+(1500 if k=="I01Z" else (800 if k=="pgma" else 500)))
		elif k in ["vamp","I022","scav"]:
			h.vamp=20
		elif k=="pams":
			h.ward=15
		elif k in ["pinv","I021"]:
			h.immune=8
		elif k in ["shar","fgdg"]:
			send_unit(h.team,0,"escort",1800,95,0)
		elif k=="pres":
			h.mana=h.max_mana
			h.hp=h.max_hp
		else:
			heal(h,425 if k=="I00M" else (1500 if k=="I01Y" else (800 if k=="pghe" else 500)))
		fx("prize",h.pos,h.pos,TEAL,0.4)
		sounds.append("loot")
	elif k in ["desc","I03X","I01E","I03T","I03N","I03M","I02M"]:
		if h.item_cd>0:
			tell("Item cooldown    "+str(ceili(h.item_cd))+"s",RED)
			return
		if k in ["desc","I03X","I01E"]:
			begin_cast(5,id)
			return
		if k=="I03T":
			h.ward=15
		elif k=="I03N":
			h.vamp=15
		elif k=="I02M":
			begin_cast(6,id)
			return
		else:
			heal(h,1600)
			h.mana=minf(h.max_mana,h.mana+300)
			for m in minions:
				if m.team==h.team and distance(h,m)<700:
					heal(m,1600)
		h.item_cd=85 if k=="I03T" else 45
		return
	elif k in TELEPORT_ITEMS:
		begin_cast(4,id)
		return
	else:
		tell(d[0]+"    •    "+d[7])
		return
	h.slots[slot]=-1
	derive(h)

func request_item(h,d):
	if d==null or d.life<=0 or not living(h):
		return
	command(h,d.pos)
	if distance(h,d)<=180:
		collect(h,d)
		h.route=[]
	else:
		h.wants=d

func ability_cost(h,i):
	var rank=max(1,h.ranks[i])
	if h.choice==0:
		if i==0:
			return EDICT[rank-1][1]
		if i==3:
			return BELL_COST[rank-1]
		return 65+10*rank
	return (125+50*rank) if i==3 else 50+20*rank

func skill_cast(h,i,target=null,dest=Vector2.ZERO):
	if not living(h) or h.bot or not trained(h,i) or h.silence>0:
		return
	if (i==3 and h.spell>0) or (i==2 and h.blink>0):
		return
	var rank=h.ranks[i]
	var c=h.choice
	if i==3 and c==5:
		tell("Reincarnation is passive")
		return
	if i==2 and c in [0,2,3] and target==null:
		tell("Select a target in range first")
		return
	if i==3 and c==4 and (target==null or target.kind!="minion"):
		tell("Target an enemy troop in range")
		return
	if not spend(h,ability_cost(h,i)):
		return
	if i==3:
		h.spell=BELL_CD[rank-1] if c==0 else SPECIAL_CD[c]
		if c==0:
			bell(h,dest,rank)
		elif c in [2,3]:
			var landing=nav.snap(dest)
			for j in (2 if c==2 else 1):
				send_unit(h.team,0,"escort",1800*rank,170*rank,0)
				var guard=minions[minions.size()-1]
				guard.pos=nav.snap(landing+Vector2(92*j,0))
				guard.route=nav.route(guard.pos,HOME[1-h.team])
				guard.next=0
			fx("ring",landing,Vector2(240,0),TONES[c],0.6)
		elif c==4:
			h.gold+=target.bounty*rank
			hit(h,target,500000,true)
		else:
			pulse(h,dest,650,550*rank)
	else:
		h.blink=RITES_CD if c==0 else 9
		if c==0:
			last_rites(h,target,rank)
		elif c==2:
			hit(h,target,100*rank+h.power)
		elif c==3:
			target.attack=2.0+rank
		elif c==4:
			for m in minions+[h]:
				if m.team==h.team and living(m) and m.pos.distance_to(dest)<300:
					heal(m,150*rank)
			fx("ring",dest,Vector2(300,0),TEAL,0.66)
		else:
			pulse(h,h.pos if c==5 else dest,320 if c==5 else 370,80*rank)
	h.cast_time=0.56
	fx("prize",h.pos,h.pos,TONES[c],0.6)
	sounds.append("loot")

# Last Rites heals an ally, or strikes an enemy and detonates for 2.5 times the damage below 30% health.
func last_rites(h,target,rank):
	if target.team==h.team:
		heal(target,100+70*rank+h.intellect)
		fx("prize",target.pos,target.pos,TEAL,0.5)
		return
	var damage=75+50*rank
	if target.hp<target.max_hp*RITES_EXECUTE:
		damage=roundi(damage*2.5)
		fx("ring",target.pos,Vector2(160,0),GOLD,0.4)
	fx("beam",target.pos,target.pos,GOLD,0.35)
	hit(h,target,damage,true)

# Bell of Judgment: a bell tolls over the area. Enemies take damage and are stunned; heroes are also silenced.
func bell(h,center,rank):
	fx("ring",center,Vector2(BELL_RADIUS,0),GOLD,0.9)
	fx("beam",center,center,GOLD,0.8)
	for foe in enemy_minions(h.team)+enemy_heroes(h.team)+camps:
		if living(foe) and foe.delay<=0 and foe.pos.distance_to(center)<=BELL_RADIUS:
			if foe.team==2 and not foe.accessible:
				continue
			hit(h,foe,100*rank,true)
			foe.stun=maxf(foe.stun,1.0+0.25*rank)
			if foe.kind=="hero":
				foe.silence=maxf(foe.silence,2.0+rank)
	sounds.append("burst")

func pulse(h,center,radius,damage):
	for foe in enemy_minions(h.team)+enemy_heroes(h.team)+camps:
		if living(foe) and foe.pos.distance_to(center)<=radius and foe.delay<=0:
			foe.attack=2.6
			hit(h,foe,damage,true)
	fx("ring",center,Vector2(radius,0),TONES[h.choice],0.56)

func special(h):
	if is_player(h):
		begin_cast(3)

func roll_drop(table,roll):
	if table<0:
		return -1
	var id=-1
	for entry in LOOT[table]:
		roll-=entry[1]
		if roll<=0:
			id=entry[0]
			break
	if id==-2:
		return CAMPAIGN[rng.randi_range(0,CAMPAIGN.size()-1)]
	if id==-3:
		return RARE[rng.randi_range(0,RARE.size()-1)]
	return id

func drop_for(h,c):
	h.clears+=1
	if is_player(h):
		stats.hunts+=1
		if c.first==1:
			stats.steals+=1
	var id=roll_drop(c.table,rng.randi_range(1,100))
	if c.elite and is_player(h):
		stats.attempts+=1
		if id<0:
			stats.misses+=1
	if id<0:
		if is_player(h):
			tell("No item this time    •    "+c.title,GOLD)
		return
	var d=ground_item(c.pos,id)
	if is_player(h):
		tell(ITEMS[id][0]+" dropped    •    Right-click to pick up",GOLD)
		sounds.append("prize" if c.elite else "loot")
	elif h.bot:
		request_item(h,d)


func guarded(core):
	for m in minions:
		if m.hp > 0 and m.team != core.team and distance(m,core) <= CORE_ZONE:
			return false
	return true

func hit(source, victim, damage, magic=false):
	if not living(victim) or winner >= 0:
		return
	if victim.kind == "shop":
		return
	if victim.kind == "hero" and victim.immune > 0:
		return
	if victim.kind=="hero" and magic:
		if victim.ward>0 or owns(victim,"I03U"):
			return
		if victim.block<=0 and (owns(victim,"spsh") or owns(victim,"I03V")):
			victim.block=20
			return
		if owns(victim,"I02N") or owns(victim,"I03V"):
			damage=roundi(damage*(0.5 if owns(victim,"I02N") else 0.7))
	if victim.kind=="hero" and not magic and victim.evade>0 and rng.randi_range(1,1000)<=victim.evade*10:
		fx("number",victim.pos,Vector2.ZERO,TEAL,0.55,"Miss")
		return
	if victim.censure>0 and source.team!=victim.team:
		damage=roundi(damage*CENSURE_BONUS)
	if victim.acid>0 and victim.kind!="core":
		damage = roundi(damage*1.24)
	if victim.kind == "core" and guarded(victim):
		damage = max(1,roundi(damage * 0.15))
	if victim.team==2 and not victim.accessible:
		return
	if victim.team == 2 and victim.first == -1:
		victim.first = source.team
	if not magic:
		var armor=victim.armor
		if victim.corrupt>0:
			armor-=10
		if victim.kind in ["minion","escort"] and aura_on(victim):
			armor+=aura_source(victim).aura_armor
		damage=max(1,roundi(damage/(1+max(0,armor)*0.06)))
	victim.hp = maxf(0,victim.hp - damage)
	victim.flash = 0.13
	victim.idle = 0.0
	if victim.kind=="hero" and source.kind in ["minion","hero","escort"] and not magic and source.reach<250:
		if owns(victim,"I01W"):
			source.attack+=0.25
		if owns(victim,"I01J") and living(source):
			hit(victim,source,roundi(damage*0.40),true)
	if source.kind == "hero" or victim.kind == "hero":
		var color = Color.WHITE if source.team == 0 else Color("ffae8a")
		fx("number",victim.pos+Vector2(42+9*sin(elapsed*17),-27),Vector2.ZERO,color,0.62,str(roundi(damage)))
	if victim.hp > 0:
		return
	if victim.kind=="hero" and victim.choice==5 and victim.ranks[3]>0 and victim.spell<=0:
		victim.hp=victim.max_hp*0.55
		victim.immune=1.5
		victim.spell=120
		tell("Reincarnation    •    A second life",GOLD)
		return
	reward(source,victim)
	if victim.team == 2:
		victim.respawn = elite_respawn if victim.elite else 35.0
		victim.engaged = false
		drop_for(source,victim)
	elif victim.kind == "core":
		winner = source.team
		sounds.append("prize" if winner == 0 else "down")
	elif victim.kind=="tower":
		sight_clock=0
		fx("prize",victim.pos,victim.pos,RED,0.7)
	elif victim.kind=="hero":
		victim.route=[]
		victim.channel=0
		victim.port=null
		victim.cast_target=null
		victim.queued=-1
		victim.patrol=[]
		if is_player(victim):
			cancel_aim()
			sight_clock=0
		victim.wants=null
		victim.respawn = 7.0
		victim.focus = null
		victim.retreat = false
		victim.chase = false
		victim.goal = SPAWN[victim.team]
		if is_player(victim):
			stats.deaths += 1
			sounds.append("down")
		elif victim.team!=player_hero().team:
			stats.kills += 1
			tell("Horde hero down   •   Push for 7 seconds",TEAL)
	fx("ring",victim.pos,Vector2(49,0),GOLD,0.36)

func nearest(origin, options, radius):
	var result = null
	var closest = radius
	for u in options:
		if living(u) and distance(origin,u) <= closest:
			result = u
			closest = distance(origin,u)
	return result

func enemy_minions(team):
	var wave = []
	for m in minions:
		if m.team != team and living(m):
			wave.append(m)
	return wave

func send_unit(team,lane,kind,hp,dmg,offset,info=[]):
	var path=routes[team*2+lane]
	var m=unit(kind,team,path[0],hp,dmg)
	m.merge({"route":path,"next":1,"delay":offset,"heading":Vector2(1 if team==0 else -1,0),"mark":null,"reach":220,"title":"Guardian","speed":320,"interval":1.2,"tier":6,"bounty":100,"experience":troop_xp(6)},true)
	if info.size()>0:
		m.title=info[0]
		m.tier=info[1]
		m.armor=info[4]
		m.bounty=info[5]
		m.interval=info[6]
		m.speed=info[7]
		m.reach=info[8]
		m.experience=troop_xp(m.tier)
	m.merge({"detour":[],"detour_next":0,"offroad":false,"detour_goal":m.pos,"braced":false,"aim_at":m.pos,"detour_arrive":TROOP_ARRIVE},true)
	minions.append(m)

func spawn_wave():
	wave_count+=1
	next_wave=wave_interval
	for team in 2:
		var stage=0
		for gate in 12:
			if team_tier(team)>=GATES[gate]:
				stage=gate
		for lane in 2:
			for style in 2:
				var row=WAVES[team*2+style][stage]
				if row.size()==0:
					continue
				var count=4 if style==1 else max(3,7-stage)
				for i in count:
					send_unit(team,lane,"minion",row[2],row[3],style*3.0+i*0.48,row)


# arrive is how close counts as reaching a waypoint. Troops use a wide
# margin: with collision, a whole wave can never stand on the same point.
func follow(u,speed,dt,arrive=0.01):
	if u.next>=u.route.size():
		return false
	var dest=u.route[u.next]
	if u.pos.distance_to(dest)>0.05:
		u.heading=(dest-u.pos).normalized()
	u.pos=u.pos.move_toward(dest,speed*dt)
	if u.pos.distance_to(dest)<arrive:
		u.next+=1
	return true

const TROOP_ARRIVE=72.0

# Stay with the lane while fighting a wave. Once clear, close on a nearby
# defensive structure even if its footprint sits away from the road.
func march(m,goal,arrive=TROOP_ARRIVE):
	m.detour=nav.route(m.pos,goal)
	m.detour_next=0
	m.detour_goal=goal
	m.detour_arrive=arrive

func advance_detour(m,speed,dt):
	if m.detour_next>=m.detour.size():
		return false
	var dest=m.detour[m.detour_next]
	m.heading=(dest-m.pos).normalized()
	m.pos=m.pos.move_toward(dest,speed*dt)
	var last=m.detour_next==m.detour.size()-1
	if m.pos.distance_to(dest)<(m.detour_arrive if last else TROOP_ARRIVE):
		m.detour_next+=1
	return true

# Where a troop should stand to hit its target: a free spot just inside its
# range, on the near side if possible, otherwise further around the target.
# This makes troops wrap around a fight instead of queueing behind allies.
func approach_point(m,target,reach):
	var away=m.pos-target.pos
	if away.length()<1:
		away=-m.heading
	away=away.normalized()
	var ring=maxf(reach-30,body_size(m)+body_size(target)+4)
	for a in [0.0,0.4,-0.4,0.8,-0.8,1.2,-1.2,1.6,-1.6,2.0,-2.0]:
		var spot=target.pos+away.rotated(a)*ring
		if not nav.open_at(spot):
			continue
		var free=true
		for o in minions+heroes:
			if o.id!=m.id and living(o) and o.pos.distance_to(spot)<body_size(m)+body_size(o)-4:
				free=false
				break
		if free:
			return spot
	return target.pos+away*ring

func wave_step(dt):
	wave_clock-=dt
	var scan=wave_clock<=0
	if scan:
		wave_clock=0.22
	var teams=[[],[]]
	if scan:
		for m in minions:
			if m.delay<=0 and living(m):
				teams[m.team].append(m)
	for m in minions:
		if not living(m):
			continue
		if m.delay>0:
			m.delay-=dt
			continue
		if m.stun>0:
			continue
		m.braced=false
		var other=1-m.team
		var ally=aura_source(m)
		var buff=ally!=null
		var speed=m.speed*(1+ally.stride if buff else 1.0)
		if scan:
			var prior=m.mark
			var radius=max(415,m.reach+55)
			m.mark=nearest(m,teams[other],radius)
			if m.mark==null:
				m.mark=nearest(m,team_heroes(other),m.reach)
			if m.mark==null and living(prior) and prior.kind in ["tower","core"] and distance(m,prior)<1050:
				m.mark=prior
			if m.mark==null:
				m.mark=nearest(m,defenses[other],960)
			if m.mark!=null:
				var gap=m.reach+(182 if m.mark.kind in ["core","tower"] else 0)
				if distance(m,m.mark)>gap and (prior==null or m.mark.id!=prior.id or m.aim_at.distance_to(m.mark.pos)>80):
					march(m,approach_point(m,m.mark,gap),24.0)
					m.aim_at=m.mark.pos
			elif prior!=null and m.offroad:
				var back=m.route[min(m.next,m.route.size()-1)]
				march(m,back)
				m.offroad=false
			elif prior!=null:
				m.detour=[]
		var target=m.mark
		if not living(target):
			if m.offroad:
				continue
			if not advance_detour(m,speed,dt):
				follow(m,speed,dt,TROOP_ARRIVE)
			continue
		var reach=m.reach+(182 if target.kind in ["tower","core"] else 0)
		if distance(m,target)>reach:
			if advance_detour(m,speed,dt):
				m.offroad=true
			elif scan:
				march(m,approach_point(m,target,reach),24.0)
				m.aim_at=target.pos
			continue
		m.braced=true
		m.heading=(target.pos-m.pos).normalized()
		if m.attack<=0:
			m.attack=m.interval/(1+ally.haste if buff else 1.0)
			m.swing=0.22
			fx("bolt",m.pos-Vector2(0,55),target.pos,team_color(m.team),0.24)
			hit(m,target,roundi(m.power*(1+ally.aura_damage if buff else 1.0)))
			if buff and m.reach<250:
				heal(m,m.power*ally.drain)
	separate()
	for i in range(minions.size()-1,-1,-1):
		if not living(minions[i]):
			minions[i].mark=null
			minions.remove_at(i)

# Collision, as in Warcraft 3: units cannot stand inside each other. Troops
# that overlap push apart. A troop that is already attacking holds its spot
# and heroes never yield, so troops arriving behind slide sideways and form a
# fighting line instead of stacking on one point. Sizes are collision radii.
func body_size(u):
	if u.kind=="hero":
		return 32.0
	if u.kind=="escort":
		return 48.0
	return 31.0

func separate():
	var bodies=[]
	for m in minions:
		if living(m) and m.delay<=0:
			bodies.append(m)
	for h in heroes:
		if living(h):
			bodies.append(h)
	var cells={}
	for k in bodies.size():
		var key=floori(bodies[k].pos.x/128.0)*4096+floori(bodies[k].pos.y/128.0)
		if cells.get(key,null)==null:
			cells[key]=[]
		cells[key].append(k)
	var pushes=[]
	for k in bodies.size():
		var u=bodies[k]
		var push=Vector2.ZERO
		if u.kind!="hero":
			var cx=floori(u.pos.x/128.0)
			var cy=floori(u.pos.y/128.0)
			for gx in range(cx-1,cx+2):
				for gy in range(cy-1,cy+2):
					for j in cells.get(gx*4096+gy,[]):
						if j==k:
							continue
						var o=bodies[j]
						var gap=u.pos-o.pos
						var room=body_size(u)+body_size(o)
						var d=gap.length()
						if d>=room:
							continue
						if d<0.5:
							gap=Vector2.from_angle(k*2.399+j)
							d=1.0
						var share=0.5
						if o.kind=="hero" or (o.braced and not u.braced):
							share=0.9
							# Slide around the blocker toward where this troop is heading.
							var side=Vector2(-gap.y,gap.x)/d
							var lean=side.dot(u.heading)
							if abs(lean)<0.05:
								lean=1.0 if u.id%2==0 else -1.0
							push+=side*sign(lean)*(room-d)*0.7
						elif u.braced and not o.braced:
							share=0.1
						push+=gap/d*(room-d)*share
		pushes.append(push)
	for k in bodies.size():
		var push=pushes[k]
		if push.length()>0.01:
			if push.length()>40:
				push=push.normalized()*40
			var dest=bodies[k].pos+push
			if nav.open_at(dest):
				bodies[k].pos=dest

func tower_step(dt):
	tower_clock-=dt
	if tower_clock<=0:
		tower_clock=0.16
		var teams=[[],[]]
		for m in minions:
			if m.delay<=0 and living(m):
				teams[m.team].append(m)
		for team in 2:
			var other=1-team
			for u in defenses[team]:
				if not living(u):
					continue
				if u.kind=="tower":
					u.attack=maxf(0,u.attack-0.16)
					u.flash=maxf(0,u.flash-0.16)
				if u.attack>0:
					continue
				var radius=u.reach if u.kind=="tower" else CORE_ZONE
				var victim=nearest(u,teams[other],radius)
				if victim==null:
					victim=nearest(u,team_heroes(other),radius)
				if victim!=null:
					u.attack=1.08
					var time=0.12+distance(u,victim)/(700.0 if u.kind=="tower" and u.quality==1 else 1800.0)
					missiles.append({"pos":u.pos,"source":u,"target":victim,"time":time,"total":time})
					if is_player(victim):
						sounds.append("warn")
	for i in range(missiles.size()-1,-1,-1):
		var m=missiles[i]
		m.time-=dt
		if m.time<=0 or not living(m.target):
			if living(m.target):
				if m.source.kind=="hero":
					land(m.source,m.target,m.damage)
				else:
					hit(m.source,m.target,m.source.power)
				fx("ring",m.target.pos,Vector2(72,0),team_color(m.source.team),0.2)
			missiles.remove_at(i)
	for i in range(drops.size()-1,-1,-1):
		drops[i].life-=dt
		if drops[i].life<=0:
			drops.remove_at(i)

func jungle_step(dt):
	for c in camps:
		if not living(c):
			c.respawn -= dt
			if c.respawn <= 0:
				c.hp = c.max_hp
				c.first = -1
				c.special = 2.6
				c.attack = 0.0
			continue
		if c.hp >= c.max_hp or c.stun > 0:
			continue
		var target = nearest(c,heroes,650.0)
		c.engaged = target != null
		if target == null:
			if c.idle > 2.5:
				heal(c,dt*c.max_hp*0.13)
				if c.hp >= c.max_hp:
					c.first = -1
					c.special = 2.6
			continue
		if c.attack <= 0:
			c.attack = c.interval
			c.swing = 0.25
			fx("bolt",c.pos,target.pos,GOLD if c.kind != "snake" else LILAC,0.23)
			hit(c,target,c.power)
		if not c.elite:
			continue
		if living(player_hero()) and distance(player_hero(),c) <= 650:
			stats.boss_time += dt
		c.special -= dt
		if c.special <= 0:
			c.special = 4.5
			strikes.append({"pos":target.pos,"time":1.15,"source":c})
			if is_player(target):
				sounds.append("warn")
	for i in range(strikes.size()-1,-1,-1):
		var s = strikes[i]
		s.time -= dt
		if not living(s.source):
			strikes.remove_at(i)
		elif s.time <= 0:
			for h in heroes:
				if living(h) and h.pos.distance_to(s.pos) <= 224.0:
					hit(s.source,h,roundi(s.source.power*1.5),true)
			fx("ring",s.pos,Vector2(240,0),RED,0.33)
			strikes.remove_at(i)

func range_to(h,target):
	return h.reach+(158 if target.kind=="core" else (82 if target.kind=="tower" else 0))

func command(h,p,focus=null):
	if not living(h):
		return
	h.port=null
	h.channel=0
	h.queued=-1
	h.cast_target=null
	h.patrol=[]
	if focus!=null and focus.team==2 and not focus.accessible:
		if is_player(h):
			tell("This region is sealed in this build",RED)
		return
	h.wants=null
	h.hold=false
	h.attack_move=false
	h.focus=focus
	h.chase=living(focus)
	h.goal=p
	h.aim=p
	h.refresh=0.4
	h.next=0
	h.route=[] if h.chase and distance(h,focus)<=range_to(h,focus) else nav.route(h.pos,p)

func halt(h):
	command(h,h.pos)
	h.route=[]
	h.hold=true

func pick_target(p,zoom=0.54):
	var u=inspect_at(p,zoom)
	if u!=null and u.team!=player_hero().team and u.kind!="shop":
		return u
	return null
func item_at(p,zoom):
	for d in drops:
		var dy=(p.y-d.pos.y)*zoom*0.8
		if d.life>0 and lit(d.pos) and ((abs(p.x-d.pos.x)*zoom<=75 and abs(dy-27)<15) or (abs(p.x-d.pos.x)*zoom<=32 and dy<=18 and dy>=-84*zoom)):
			return d
	return null

func patrol_to(p):
	order("patrol",{"to":p})

func manual_move(p,zoom=0.54,attack=false):
	var d=item_at(p,zoom)
	if d!=null:
		order("pickup",{"drop":d.id})
		return
	var target=pick_target(p,zoom)
	order("move",{"to":p,"target":target.id if target!=null else 0,"attack":attack})
	if target==null:
		fx("ring",nav.snap(p),Vector2(90,0),RED if attack else TEAL,0.42)

# Player orders. Input code turns clicks and keys into small orders made only
# of numbers, text and points, then the match applies them here. Units are
# named by id. A future server would receive these same orders from every
# player, apply them, and send the results back.
var orders=[]

func order(kind,data={},h=null):
	if h==null:
		h=player_hero()
	if h==null:
		return false
	var o={"kind":kind,"hero":h.id,"time":elapsed}
	o.merge(data,true)
	orders.append(o)
	if orders.size()>400:
		orders.remove_at(0)
	return apply_order(o)

func apply_order(o):
	var h=null
	for u in heroes:
		if u.id==o.hero:
			h=u
	if h==null:
		return false
	var kind=o.kind
	if kind=="move":
		var target=find_unit(o.get("target",0))
		command(h,target.pos if target!=null else o.to,target)
		if target==null:
			h.attack_move=o.get("attack",false)
		return true
	if kind=="patrol":
		command(h,o.to)
		h.patrol=[h.pos,nav.snap(o.to)]
		h.attack_move=true
		return true
	if kind=="pickup":
		request_item(h,find_drop(o.drop))
		return true
	if kind=="stop":
		halt(h)
		if not o.get("hold",true):
			h.hold=false
			h.attack=maxf(h.attack,0.3)
		return true
	if kind=="cast":
		return cast_at(h,o.skill,find_unit(o.get("target",0)),o.get("to",h.pos),o.get("item",-1))
	if kind=="learn":
		return learn(h,o.skill)
	if kind=="buy":
		return buy(h,o.item,find_unit(o.shop))
	if kind=="sell":
		sell_slot(h,o.slot,find_unit(o.shop))
		return true
	if kind=="item":
		use_slot(h,o.slot,o.drop)
		return true
	return false

func blink(h,direction,using_item=false):
	if using_item and not (owns(h,"desc") or owns(h,"I01E") or owns(h,"I03X")):
		return
	if not using_item and not trained(h,2):
		return
	if not living(h) or (not using_item and h.blink>0) or direction.length()<0.01:
		return
	var old=h.pos
	var destination=nav.snap(old+direction.normalized()*minf(1000,direction.length()))
	for c in camps:
		if living(c) and destination.distance_to(c.pos)<168:
			var side=(old-c.pos).normalized().rotated(1.17)
			destination=nav.snap(c.pos+side*minf(340,h.reach-20))
			break
	if old.distance_to(destination)>1140 or old.distance_to(destination)<40:
		if is_player(h):
			tell("Blink blocked   •   Aim for open ground",RED)
		return
	if not using_item and not spend(h,50):
		return
	h.pos=destination
	h.immune=0.25
	if using_item:
		h.item_cd=20 if owns(h,"I01E") else 30
	else:
		h.blink=BLINK_TIME[max(0,h.ranks[2]-1)]
	halt(h)
	sight_clock=0
	h.goal=h.pos
	h.route=[]
	h.wants=null
	h.chase=false
	fx("blink",old,h.pos,team_color(h.team),0.32)
	if is_player(h):
		sounds.append("blink")

func get_target(h):
	if living(h.focus) and distance(h,h.focus)<=range_to(h,h.focus)+1:
		return h.focus
	if h.walking and not h.attack_move:
		return null
	var other=1-h.team
	var foe=nearest(h,team_heroes(other),h.reach)
	if foe!=null:
		return foe
	var t=nearest(h,enemy_minions(h.team),h.reach)
	if t==null:
		t=nearest(h,defenses[other],h.reach+82)
	return t

func burst(h,target=null):
	if not living(h) or h.burst > 0 or h.channel > 0 or h.silence > 0 or h.stun > 0 or not trained(h,0):
		return
	if h.bot:
		target=get_target(h)
	if not living(target):
		return
	if not h.bot and (not target_ok(h,0,target) or distance(h,target)>cast_range(h,0)):
		return
	if not spend(h,ability_cost(h,0)):
		return
	h.burst = EDICT[h.ranks[0]-1][2] if h.choice==0 else (CYCLES[h.choice] if not h.bot else BURST_CD)
	h.swing = 0.2
	h.cast_time=0.56
	var pos = target.pos
	var radius = 295 if h.choice==0 else (380 if h.choice==5 else 285)
	var color = TONES[h.choice] if not h.bot else RED
	fx("ring",pos,Vector2(radius,0),color,0.42)
	var victims = []
	for u in enemy_heroes(h.team) + defenses[1-h.team] + enemy_minions(h.team) + camps:
		if u.team == 2 and target.team!=2:
			continue
		if living(u) and u.delay<=0 and pos.distance_to(u.pos) <= radius:
			victims.append(u)
	if h.choice==0:
		fx("beam",pos,pos,GOLD,0.4)
		for u in victims:
			u.censure=CENSURE_MARK
	if h.choice==2 and target.team==h.team:
		heal(target,180*h.ranks[0]+h.intellect)
		fx("prize",target.pos,target.pos,TEAL,0.45)
		sounds.append("loot")
		return
	if h.choice==2:
		heal(h,100*h.ranks[0])
		for ally in minions:
			if ally.team==h.team and distance(ally,h)<600:
				heal(ally,85*h.ranks[0])
	for u in victims:
		var damage=EDICT[h.ranks[0]-1][0] if h.choice==0 else 70*h.ranks[0]+h.power+h.intellect
		if h.choice==1 and u.kind!="core":
			u.attack = maxf(1.65,u.attack)
		if h.choice==3:
			heal(h,40*h.ranks[0])
		if h.choice==4:
			u.acid = 3.5
		if h.choice==5:
			damage += 9
		hit(h,u,damage,true)
	if is_player(h):
		sounds.append("burst")

func auto_attack(h,target):
	h.hits+=1
	h.attack=h.interval
	h.swing=0.22
	if is_player(h):
		sounds.append("attack")
	var ranged=h.reach>=250
	if not ranged:
		fx("bolt",h.pos-Vector2(0,88),target.pos,team_color(h.team),0.21)
	var damage=h.power
	var roll=rng.randi_range(1,10000)
	if owns(h,"I004") and roll<=5000:
		damage*=5
	elif owns(h,"I00N") and roll<=4000:
		damage*=3
	elif owns(h,"I00K") and roll<=1500:
		damage*=3
	if target.kind not in ["tower","core"]:
		if target.kind=="hero" and owns(h,"I026"):
			var steal=minf(35,target.mana)
			target.mana-=steal
			h.mana=minf(h.max_mana,h.mana+steal)
		if owns(h,"I02J") and roll<=1100:
			damage+=450
			target.attack=maxf(target.attack,1.5)
		elif owns(h,"I00Q") and roll<=725:
			damage+=300
			target.attack=maxf(target.attack,1.0)
		if owns(h,"ocor") or owns(h,"I044") or owns(h,"I010") or owns(h,"I01B"):
			target.corrupt=3.5
		if owns(h,"ofro") or owns(h,"I002") or owns(h,"oslo"):
			target.attack+=0.16
		if owns(h,"oven"):
			damage+=12
	if damage>=h.power*3:
		fx("number",target.pos-Vector2(0,60),Vector2.ZERO,RED,0.8,str(damage)+"!")
	if ranged:
		var time=distance(h,target)/HERO_MISSILE
		missiles.append({"pos":h.pos,"source":h,"target":target,"time":time,"total":time,"damage":damage,"lift":88})
		return
	land(h,target,damage)

# An attack arriving. Ranged attacks call this when the missile lands.
func land(h,target,damage):
	var old=target.hp
	hit(h,target,damage)
	if target.kind not in ["tower","core"] and living(h):
		heal(h,(old-target.hp)*(h.drain+(0.3 if h.vamp>0 else 0.0)))


func hero_step(h,dt):
	if not living(h):
		h.respawn-=dt
		if h.respawn<=0:
			h.hp=h.max_hp
			h.mana=h.max_mana
			h.pos=SPAWN[h.team]
			h.goal=h.pos
			h.immune=1.5
			h.idle=0
		return
	for key in ["tele_cd","burst","blink","immune","spell","rage","refresh","cast_time","item_cd","ward","block","vamp","burn","salve"]:
		h[key]=maxf(0,h[key]-dt)
	h.mana=minf(h.max_mana,h.mana+dt*h.mregen)
	heal(h,dt*h.regen)
	if h.salve>0:
		heal(h,dt*550.0/18.0)
		h.mana=minf(h.max_mana,h.mana+dt*400.0/18.0)
	if h.pos.distance_to(SPAWN[h.team])<425 and h.idle>1.5:
		heal(h,dt*h.max_hp*0.17)
		h.mana=minf(h.max_mana,h.mana+dt*h.max_mana*0.17)
	if h.burn<=0 and owns(h,"I00L"):
		h.burn=1.0
		fx("ring",h.pos,Vector2(260,0),RED,0.5)
		for foe in enemy_minions(h.team)+camps+enemy_heroes(h.team):
			if living(foe) and distance(h,foe)<=260:
				hit(h,foe,300,true)
	h.walking=false
	if h.stun>0:
		return
	var steering=is_player(h) and move_vector.length()>0
	if steering:
		h.route=[]
		h.wants=null
		h.chase=false
		h.channel=0
		h.port=null
		h.focus=null
		h.queued=-1
		h.cast_target=null
		h.patrol=[]
		h.attack_move=false
		var step_dir=move_vector*h.speed*dt
		for offset in [step_dir,Vector2(step_dir.x,0),Vector2(0,step_dir.y)]:
			if offset.length()>0 and nav.open_at(h.pos+offset):
				h.pos=h.pos+offset
				h.heading=offset.normalized()
				h.walking=true
				break
	if h.channel>0:
		port_step(h,dt)
		return
	if h.queued>=0:
		approach_cast(h,dt)
		return
	if h.patrol.size()==2 and h.next>=h.route.size():
		h.patrol=[h.patrol[1],h.patrol[0]]
		h.route=nav.route(h.pos,h.patrol[1])
		h.next=0
	if not living(h.focus):
		if h.chase:
			h.route=[]
		h.focus=null
		h.chase=false
	if h.wants!=null:
		if h.wants.life<=0 or distance(h,h.wants)<=180:
			collect(h,h.wants)
			h.wants=null
			h.route=[]
	var closing=h.chase and distance(h,h.focus)>range_to(h,h.focus)
	if closing and h.refresh<=0 and (h.focus.pos.distance_to(h.aim)>96 or h.next>=h.route.size()):
		command(h,h.focus.pos,h.focus)
	if not steering and (not h.chase or closing) and h.next<h.route.size():
		if not h.attack_move or get_target(h)==null:
			h.walking=follow(h,h.speed,dt)
	var target=get_target(h)
	if target!=null and h.attack<=0 and not steering:
		h.heading=(target.pos-h.pos).normalized()
		auto_attack(h,target)

# Simple bot for every seat without a human. "east" mirrors the map for team 0.
func decide(h):
	var home=SPAWN[h.team]
	var east=1 if h.team==1 else -1
	if not living(h) or elapsed<1.2 or h.wants!=null:
		return
	if h.hp<h.max_hp*0.28:
		h.retreat=true
	if h.hp>=h.max_hp*0.87:
		h.retreat=false
	if h.retreat:
		if h.goal!=home:
			command(h,home)
		return
	if h.pos.distance_to(home)<1000 and h.gold>=3000 and not owns(h,"I007"):
		if put(h,ID["I007"]):
			h.gold-=3000
	if h.pos.distance_to(home)<1000 and h.gold>=10000:
		if put(h,ID["I000"]):
			h.gold-=10000
	var target=nearest(h,enemy_heroes(h.team),610)
	if target==null and h.tier>=6 and int(elapsed)%125<44:
		for c in camps:
			if living(c) and c.code=="nanw":
				target=c
				break
	if target==null:
		target=nearest(h,enemy_minions(h.team),880)
	if target==null and h.pos.x*east>1050:
		if h.goal!=Vector2(0,-670) or h.next>=h.route.size():
			command(h,Vector2(0,-670))
			h.attack_move=true
		return
	if target==null:
		target=nearest(h,defenses[1-h.team],2100)
		if target==null:
			target=cores[1-h.team]
	if h.focus!=target or not h.chase:
		command(h,target.pos,target)
	if distance(h,target)<=range_to(h,target) and h.burst<=0:
		burst(h)


func step(dt):
	if winner >= 0:
		return
	elapsed += dt
	income_time+=dt
	if income_time>=0.9999999:
		income_time-=1
		for h in heroes:
			h.gold+=35
	if inspected!=null and not living(inspected):
		close_panel()
	notice_time -= dt
	next_wave -= dt
	if next_wave <= 0:
		spawn_wave()
	for i in range(visuals.size()-1,-1,-1):
		visuals[i].life -= dt
		if visuals[i].life <= 0:
			visuals.remove_at(i)
	for u in heroes + minions + camps + cores:
		u.idle += dt
		for key in ["attack","flash","swing","acid","corrupt","stun","silence","censure"]:
			u[key] = maxf(0,u[key]-dt)
	ai_timer -= dt
	if ai_timer <= 0:
		ai_timer = 0.37 / rival_strength
		for h in heroes:
			if h.bot:
				decide(h)
	for h in heroes:
		hero_step(h,dt)
	wave_step(dt)
	tower_step(dt)
	jungle_step(dt)
	sight_clock-=dt
	if sight_clock<=0:
		sight_clock=0.1
		update_sight()

	if elapsed >= LIMIT and winner == -1:
		# Core health decides a timeout. Camp clears break a tie.
		var lead = cores[0].hp - cores[1].hp
		if lead == 0:
			lead = team_clears(0) - team_clears(1)
		winner = 0 if lead > 0 else (1 if lead < 0 else 2)
		sounds.append("prize" if winner == 0 else "down")

func release_targets():
	missiles=[]
	for m in minions:
		m.mark=null
	for h in heroes:
		h.focus = null
		h.port=null
		h.cast_target=null
		h.wants=null
