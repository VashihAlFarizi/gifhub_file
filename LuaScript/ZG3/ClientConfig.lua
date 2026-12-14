-- 自动生成, 配表专用
local LTConfig = LTConfig
local TableGetValue = LTConfig.TableGetValue
local TableGetIndex = LTConfig.TableGetIndex
local TableLoadTable = LTConfig.TableLoadTable
local function _GetConfig(dict, id)
local a = dict._cache[id]
if a == nil then
a = dict.Load(id)
if a ~= nil then dict._cache[id] = a end
end
return a
end
-- 普通表
-- ActionConfig
local function InitConfig()
local dict = {}
LTConfig.ActionConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ActionConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ActionConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.ModelId = TableGetValue(15, 0, index)
cfg.Type = TableGetValue(3, 1, index)
cfg.AniName = TableGetValue(7, 0, index)
cfg.Equip = TableGetValue(3, 2, index)
cfg.Group = TableGetValue(3, 3, index)
cfg.Layer = TableGetValue(3, 4, index)
cfg.WrapMode = TableGetValue(3, 5, index)
cfg.Velocity = TableGetValue(8, 0, index)
cfg.ActionEffect = TableGetValue(11, 0, index)
cfg.ActionEffectFrames = TableGetValue(14, 0, index)
cfg.FootEffectId = TableGetValue(11, 1, index)
cfg.FootPlayPer = TableGetValue(14, 1, index)
cfg.Enable = TableGetValue(1, 0, index)
cfg.NoPreCrossfade = TableGetValue(1, 1, index)
cfg.NoFolCrossfade = TableGetValue(1, 2, index)
cfg.OnlyBone = TableGetValue(15, 1, index)
cfg.OnlyBoneWhenMove = TableGetValue(1, 3, index)
cfg.OnlyBreakBone = TableGetValue(15, 2, index)
cfg.Speed = TableGetValue(6, 0, index)
cfg.BlendMode = TableGetValue(7, 1, index)
cfg.Audios = TableGetValue(7, 2, index)
cfg.IsUI = TableGetValue(3, 6, index)
return cfg
end
dict.count = 1511
-- ID常量
dict.NormalAttack = 54100000
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ActivityConfig
local function InitConfig()
local dict = {}
LTConfig.ActivityConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ActivityConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ActivityConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.Type = TableGetValue(3, 1, index)
cfg.Closed = TableGetValue(1, 0, index)
cfg.IsRaid = TableGetValue(1, 1, index)
cfg.RaidId = TableGetValue(3, 2, index)
cfg.QuestId = TableGetValue(11, 0, index)
cfg.MinLevel = TableGetValue(3, 3, index)
cfg.MaxLevel = TableGetValue(3, 4, index)
cfg.NeedTeam = TableGetValue(1, 2, index)
cfg.NpcId = TableGetValue(11, 1, index)
cfg.OpenDay = TableGetValue(11, 2, index)
cfg.StartTime = TableGetValue(11, 3, index)
cfg.EndTime = TableGetValue(11, 4, index)
cfg.TimesPerDay = TableGetValue(3, 5, index)
cfg.ActiveDegree = TableGetValue(3, 6, index)
cfg.MaxActiveDegree = TableGetValue(3, 7, index)
cfg.Description = TableGetValue(7, 1, index)
cfg.ImageId = TableGetValue(3, 8, index)
cfg.EventId = TableGetValue(3, 9, index)
return cfg
end
dict.count = 4
-- ID常量
dict.PvpBattle = 63300006
dict.Investment = 63300009
dict.ths = 63300010
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ArenaConfig
local function InitConfig()
local dict = {}
LTConfig.ArenaConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ArenaConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ArenaConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.UpRanking = TableGetValue(3, 1, index)
cfg.DownRanking = TableGetValue(3, 2, index)
cfg.MoneyPerDay = TableGetValue(3, 3, index)
cfg.CreditPerDay = TableGetValue(3, 4, index)
cfg.FightReward = TableGetValue(3, 5, index)
cfg.WinMoney = TableGetValue(3, 6, index)
cfg.WinCredit = TableGetValue(3, 7, index)
cfg.UpRange = TableGetValue(3, 8, index)
cfg.DownRange = TableGetValue(3, 9, index)
cfg.UpRangeRate = TableGetValue(11, 0, index)
cfg.UpNumber = TableGetValue(11, 1, index)
cfg.DownNumber = TableGetValue(3, 10, index)
return cfg
end
dict.count = 11
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- AttributeNameConfig
local function InitConfig()
local dict = {}
LTConfig.AttributeNameConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('AttributeNameConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('AttributeNameConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.AttributeName = TableGetValue(7, 0, index)
return cfg
end
dict.count = 21
-- ID常量
dict.MaxHp = 1
dict.HpReg = 2
dict.MaxCost = 3
dict.CostReg = 4
dict.Dam = 5
dict.CritRate = 6
dict.CritDamMultiple = 7
dict.AntiCritRate = 8
dict.AntiCritDamMultiple = 9
dict.PhyDef = 10
dict.IgnorePhyDef = 11
dict.MagDef = 12
dict.IgnoreMagDef = 13
dict.PierceRate = 14
dict.BlockRate = 15
dict.Block = 16
dict.DamIncrease = 17
dict.DamReduce = 18
dict.Speed = 19
dict.AttackSpeed = 20
dict.AttackRange = 21
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- BattleIndicatorConfig
local function InitConfig()
local dict = {}
LTConfig.BattleIndicatorConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('BattleIndicatorConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('BattleIndicatorConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.ShownName = TableGetValue(7, 1, index)
cfg.ShownText = TableGetValue(7, 2, index)
cfg.Type = TableGetValue(3, 1, index)
cfg.JobStateId = TableGetValue(11, 0, index)
return cfg
end
dict.count = 12
-- ID常量
dict.Kill = 1
dict.CoKill = 2
dict.LastHit = 3
dict.Assist = 4
dict.DealDamageRatio = 5
dict.GetDamageRatio = 6
dict.ObjectiveKill = 7
dict.ObjectiveTime = 8
dict.MaxKillstreak = 9
dict.Shield = 10
dict.Heal = 11
dict.DamageDealGetRate = 12
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- BlockConfig
local function InitConfig()
local dict = {}
LTConfig.BlockConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('BlockConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('BlockConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.ItemId = TableGetValue(3, 1, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.Type = TableGetValue(3, 2, index)
cfg.Subtype = TableGetValue(3, 3, index)
cfg.Space = TableGetValue(8, 0, index)
cfg.SubDir = TableGetValue(7, 1, index)
cfg.ResName = TableGetValue(7, 2, index)
cfg.AraFileName = TableGetValue(7, 3, index)
cfg.AreFileName = TableGetValue(7, 4, index)
cfg.RenderStyleId = TableGetValue(3, 4, index)
cfg.Scale = TableGetValue(3, 5, index)
cfg.UseType = TableGetValue(3, 6, index)
cfg.JudgeDistance = TableGetValue(3, 7, index)
return cfg
end
dict.count = 13
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- BlueprintConfig
local function InitConfig()
local dict = {}
LTConfig.BlueprintConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('BlueprintConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('BlueprintConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Type = TableGetValue(3, 1, index)
cfg.Category = TableGetValue(3, 2, index)
cfg.Order = TableGetValue(2, 0, index)
cfg.UnlockType = TableGetValue(3, 3, index)
cfg.UnlockNum = TableGetValue(3, 4, index)
cfg.LearnType = TableGetValue(3, 5, index)
cfg.DrawingId = TableGetValue(7, 0, index)
cfg.Points = TableGetValue(3, 6, index)
cfg.Raw = TableGetValue(11, 0, index)
cfg.Num = TableGetValue(11, 1, index)
cfg.ProductId = TableGetValue(3, 7, index)
cfg.ProductNum = TableGetValue(3, 8, index)
cfg.Time = TableGetValue(6, 0, index)
cfg.IsLearned = TableGetValue(3, 9, index)
cfg.IsShow = TableGetValue(1, 0, index)
return cfg
end
dict.count = 156
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- BombConfig
local function InitConfig()
local dict = {}
LTConfig.BombConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('BombConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('BombConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.EffectID = TableGetValue(3, 1, index)
cfg.EffectTarget = TableGetValue(3, 2, index)
cfg.TargetType = TableGetValue(3, 3, index)
cfg.EnemyOnly = TableGetValue(1, 0, index)
cfg.IgnoreTarget = TableGetValue(1, 1, index)
cfg.EffectArea = TableGetValue(6, 0, index)
cfg.BuffId = TableGetValue(3, 4, index)
cfg.BuffTime = TableGetValue(6, 1, index)
cfg.BuffRate = TableGetValue(6, 2, index)
cfg.HurtTemplate = TableGetValue(3, 5, index)
cfg.TargetNumber = TableGetValue(3, 6, index)
return cfg
end
dict.count = 4
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- BuildingConfig
local function InitConfig()
local dict = {}
LTConfig.BuildingConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('BuildingConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('BuildingConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Desc = TableGetValue(7, 0, index)
cfg.ObjMod = TableGetValue(7, 1, index)
cfg.ObjBrokenMod = TableGetValue(7, 2, index)
cfg.ObjDestroyMod = TableGetValue(7, 3, index)
cfg.ObjIcon = TableGetValue(7, 4, index)
cfg.RepairIcon = TableGetValue(7, 5, index)
cfg.UIIcon = TableGetValue(7, 6, index)
cfg.ButtonText = TableGetValue(7, 7, index)
cfg.MiniMapIcon = TableGetValue(7, 8, index)
cfg.MiniMapIconOrder = TableGetValue(2, 0, index)
cfg.OpIcon = TableGetValue(7, 9, index)
cfg.ObjRange = TableGetValue(6, 0, index)
cfg.OpCircleDiameter = TableGetValue(6, 1, index)
cfg.OpCond = TableGetValue(7, 10, index)
cfg.ObjAct = TableGetValue(7, 11, index)
cfg.PlayerAct = TableGetValue(7, 12, index)
cfg.OpAudio = TableGetValue(7, 13, index)
cfg.PlaceAudio = TableGetValue(7, 14, index)
cfg.PlaceCond = TableGetValue(7, 15, index)
cfg.Weight = TableGetValue(3, 1, index)
cfg.Formula = TableGetValue(11, 0, index)
cfg.RawUplimit = TableGetValue(3, 2, index)
cfg.SupportUplimit = TableGetValue(3, 3, index)
cfg.ProductUplimit = TableGetValue(3, 4, index)
cfg.UpgradeStuff = TableGetValue(7, 16, index)
cfg.UpgradeTime = TableGetValue(3, 5, index)
cfg.NextLevelId = TableGetValue(3, 6, index)
cfg.BuildingHeight = TableGetValue(6, 2, index)
cfg.Length = TableGetValue(3, 7, index)
cfg.Width = TableGetValue(3, 8, index)
cfg.MaxNum = TableGetValue(2, 1, index)
cfg.UpspringAction = TableGetValue(7, 17, index)
cfg.CollisionType = TableGetValue(2, 2, index)
cfg.CollisionRadius = TableGetValue(6, 3, index)
cfg.OffsetX = TableGetValue(6, 4, index)
cfg.OffsetZ = TableGetValue(6, 5, index)
cfg.CollisionX = TableGetValue(6, 6, index)
cfg.CollisionZ = TableGetValue(6, 7, index)
cfg.DisLeft = TableGetValue(6, 8, index)
cfg.DisRight = TableGetValue(6, 9, index)
cfg.IsBornBuilt = TableGetValue(2, 3, index)
cfg.BornPos = TableGetValue(7, 18, index)
cfg.CanRetrieve = TableGetValue(1, 0, index)
cfg.IsDoor = TableGetValue(1, 1, index)
cfg.OpenDoorRadius = TableGetValue(6, 10, index)
cfg.OpenDoorAnimation = TableGetValue(7, 19, index)
cfg.CloseDoorAnimation = TableGetValue(7, 20, index)
cfg.InteractPara = TableGetValue(3, 9, index)
cfg.EnemyAttackAble = TableGetValue(1, 2, index)
cfg.PlayerAttackAble = TableGetValue(1, 3, index)
cfg.Durability = TableGetValue(3, 10, index)
cfg.FixMaterial = TableGetValue(7, 21, index)
cfg.FixPercent = TableGetValue(6, 11, index)
cfg.RemoveCollision = TableGetValue(1, 4, index)
cfg.HurtAction = TableGetValue(7, 22, index)
cfg.BuildingCond = TableGetValue(7, 23, index)
cfg.BuildingConsume = TableGetValue(7, 24, index)
cfg.HurtedPercent = TableGetValue(6, 12, index)
cfg.HurtedEffect = TableGetValue(3, 11, index)
cfg.StopWorkingPercent = TableGetValue(6, 13, index)
return cfg
end
dict.count = 21
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- BuildingRustConfig
local function InitConfig()
local dict = {}
LTConfig.BuildingRustConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('BuildingRustConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('BuildingRustConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.NumValue1 = TableGetValue(6, 0, index)
cfg.NumValue2 = TableGetValue(6, 1, index)
cfg.NumValue3 = TableGetValue(6, 2, index)
cfg.NumLimit = TableGetValue(3, 1, index)
cfg.DamageValue1 = TableGetValue(6, 3, index)
cfg.DamageValue2 = TableGetValue(6, 4, index)
cfg.DamageValue3 = TableGetValue(6, 5, index)
cfg.DamageLimit = TableGetValue(3, 2, index)
cfg.DamageFluctuateValue1 = TableGetValue(6, 6, index)
cfg.DamageFluctuateValue2 = TableGetValue(6, 7, index)
return cfg
end
dict.count = 60
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- BuffConfig
local function InitConfig()
local dict = {}
LTConfig.BuffConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('BuffConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('BuffConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.GroupId = TableGetValue(3, 1, index)
cfg.Level = TableGetValue(3, 2, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.Description = TableGetValue(7, 1, index)
cfg.Duration = TableGetValue(6, 0, index)
cfg.HurtInterval = TableGetValue(6, 1, index)
cfg.BuffStatFactorId = TableGetValue(11, 0, index)
cfg.BuffStatValue = TableGetValue(14, 0, index)
cfg.BuffStatFactor = TableGetValue(14, 1, index)
cfg.DetonatorId = TableGetValue(3, 3, index)
cfg.RemoveByLeaving = TableGetValue(1, 0, index)
cfg.Type = TableGetValue(3, 4, index)
cfg.PartType = TableGetValue(3, 5, index)
cfg.IsHidden = TableGetValue(1, 1, index)
cfg.ForceAddNeverClear = TableGetValue(1, 2, index)
cfg.IsControlDebuff = TableGetValue(1, 3, index)
cfg.IsTaunt = TableGetValue(1, 4, index)
cfg.IsBreakAction = TableGetValue(1, 5, index)
cfg.IsBreakSkill = TableGetValue(1, 6, index)
cfg.IsFreezeAction = TableGetValue(1, 7, index)
cfg.IsInvincible = TableGetValue(1, 8, index)
cfg.IsInvisible = TableGetValue(1, 9, index)
cfg.UnitStateId = TableGetValue(11, 1, index)
cfg.ReleaserDeadClean = TableGetValue(1, 10, index)
cfg.DeadKeep = TableGetValue(1, 11, index)
cfg.OfflineKeep = TableGetValue(3, 6, index)
cfg.MaxTier = TableGetValue(3, 7, index)
cfg.ShowName = TableGetValue(1, 12, index)
cfg.Icon = TableGetValue(7, 2, index)
cfg.EffectIds = TableGetValue(11, 2, index)
cfg.BuffImageId = TableGetValue(3, 8, index)
cfg.HpNoLessThan = TableGetValue(3, 9, index)
cfg.CostModify = TableGetValue(6, 2, index)
cfg.BuffStatStackValue = TableGetValue(14, 2, index)
cfg.IsTriggerOnAdd = TableGetValue(1, 13, index)
cfg.HurtId = TableGetValue(3, 10, index)
cfg.ImmuneGroup = TableGetValue(11, 3, index)
cfg.ImmuneDebuff = TableGetValue(1, 14, index)
cfg.IsHealImmune = TableGetValue(1, 15, index)
cfg.ActionGroupId = TableGetValue(3, 11, index)
cfg.SkillStateId = TableGetValue(3, 12, index)
cfg.BuffAction = TableGetValue(11, 4, index)
cfg.TransformType = TableGetValue(2, 0, index)
cfg.TransformId = TableGetValue(3, 13, index)
cfg.TransformJob = TableGetValue(11, 5, index)
cfg.TransformJobId = TableGetValue(11, 6, index)
cfg.VehicleId = TableGetValue(3, 14, index)
cfg.ReplaceModelId = TableGetValue(3, 15, index)
cfg.IsEffectConnect = TableGetValue(15, 0, index)
cfg.PerDropBlood = TableGetValue(6, 3, index)
cfg.ChangeCameraDistance = TableGetValue(6, 4, index)
cfg.ChangeVerticalAngle = TableGetValue(2, 1, index)
cfg.ChangeHorizonAngle = TableGetValue(2, 2, index)
cfg.AddSkillRangeRate = TableGetValue(6, 5, index)
return cfg
end
dict.count = 130
-- ID常量
dict.GuanningFlagBuff = 52606701
dict.ShenJian = 52608001
dict.ZhongNuZhuZha = 52608101
dict.hzwSitDown = 52609001
dict.hzwPunishWine = 52609101
dict.hzwSit = 52609301
dict.PVPRespawnProtect = 52613001
dict.ZhongNuJianSu = 52616001
dict.ImmuneInvisible = 52618301
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- CameraParameterConfig
local function InitConfig()
local dict = {}
LTConfig.CameraParameterConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('CameraParameterConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('CameraParameterConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.VsFov = TableGetValue(14, 0, index)
cfg.VsDistance = TableGetValue(14, 1, index)
cfg.VsVerticalAngle = TableGetValue(14, 2, index)
cfg.VsHorizonAngle = TableGetValue(14, 3, index)
cfg.VsDefaultTargetMove = TableGetValue(14, 4, index)
cfg.VsPeaceToWar = TableGetValue(6, 0, index)
cfg.VsWarToPeace = TableGetValue(6, 1, index)
cfg.CsFov = TableGetValue(14, 5, index)
cfg.CsDistance = TableGetValue(14, 6, index)
cfg.CsVerticalAngle = TableGetValue(14, 7, index)
cfg.CsHorizonAngle = TableGetValue(14, 8, index)
cfg.CsDefaultTargetMove = TableGetValue(14, 9, index)
cfg.CsPeaceToWar = TableGetValue(6, 2, index)
cfg.CsWarToPeace = TableGetValue(6, 3, index)
cfg.ScreenSwitchTime = TableGetValue(6, 4, index)
cfg.WarDelayTime = TableGetValue(6, 5, index)
return cfg
end
dict.count = 15
-- ID常量
dict.Default = 99000000
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- CameraShakeConfig
local function InitConfig()
local dict = {}
LTConfig.CameraShakeConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('CameraShakeConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('CameraShakeConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Delay = TableGetValue(6, 0, index)
cfg.PositionInfleunce = TableGetValue(8, 0, index)
cfg.RotationInfleunce = TableGetValue(8, 1, index)
cfg.Magnitude = TableGetValue(6, 1, index)
cfg.Roughness = TableGetValue(6, 2, index)
cfg.FadeIn = TableGetValue(6, 3, index)
cfg.FadeOut = TableGetValue(6, 4, index)
cfg.Name = TableGetValue(7, 0, index)
return cfg
end
dict.count = 4
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ChatConfig
local function InitConfig()
local dict = {}
LTConfig.ChatConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ChatConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ChatConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Type = TableGetValue(2, 0, index)
cfg.Content = TableGetValue(15, 0, index)
cfg.CoolDown = TableGetValue(6, 0, index)
cfg.Random = TableGetValue(10, 0, index)
return cfg
end
dict.count = 32
-- ID常量
dict.KILL_MONSTER = 13000001
dict.LOW_HP = 13000002
dict.ASLEEP = 13000003
dict.GET_HEAL = 13000004
dict.RARE_MONSTER = 13000005
dict.LEVEL_UP = 13000006
dict.MULTI_KILL = 13000007
dict.ITEM_CD = 13000008
dict.BAG_FULL = 13000009
dict.NO_MONEY = 13000010
dict.KILL_BOSS = 13000011
dict.FIND_TREASURE = 13000012
dict.DRESS_UP = 13000013
dict.ENTER_SENCE = 13000014
dict.C_HUNGRY = 13000015
dict.C_THIRSTY = 13000016
dict.TOILET = 13000017
dict.DANGEROUS = 13000018
dict.SMELLY = 13000019
dict.LOW_MIND = 13000020
dict.ENTER_STORE = 13000021
dict.PURCHASE_SUCCEEDS = 13000022
dict.BATH = 13000023
dict.KILL_PLAYER = 13000024
dict.PLAYER_BODY = 13000025
dict.EAT_FOOD = 13000026
dict.SENCE = 13000027
dict.KEEP_LUMBER = 13000028
dict.SNOW = 13000029
dict.STORY = 13000030
dict.SAKURA = 13000031
dict.DOGHINT = 13000032
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ColorConfig
local function InitConfig()
local dict = {}
LTConfig.ColorConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ColorConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ColorConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Color = TableGetValue(7, 0, index)
return cfg
end
dict.count = 44
-- ID常量
dict.BOSS_HP_1 = 63200001
dict.NpcNameColor = 63200015
dict.PlayNameColor = 63200016
dict.OthersNameColor = 63200017
dict.PlayNameOutline = 63200018
dict.OthersNameOutline = 63200019
dict.NpcNameOutline = 63200020
dict.RaidSelectDisableModelColor = 63200021
dict.RaidSelectDisableModelTopColor = 63200022
dict.RaidSelectDisableRoadColor = 63200023
dict.RaidSelectDisableLineColor = 63200024
dict.RaidSelectBackgroundColor = 63200025
dict.SelectedChapterTitle = 63200026
dict.UnselectedChapterTitle = 63200027
dict.DisabledChapterTitle = 63200028
dict.TeammateNameColor = 63200029
dict.TeammateNameOutline = 63200030
dict.TeammateHpColor = 63200031
dict.EnemyNameColor = 63200032
dict.EnemyNameOutline = 63200033
dict.EnemyHpColor = 63200034
dict.DialogPlayerName = 63200035
dict.PVPOtherColor = 63200036
dict.PVPOtherOutline = 63200037
dict.PVPOtherHPColor = 63200038
dict.PVPMyTeamColor = 63200039
dict.PVPMyTeamOutline = 63200040
dict.PVPMyTeamHPColor = 63200041
dict.PVPMyColor = 63200042
dict.PVPMyOutline = 63200043
dict.PVPMyHPColor = 63200044
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- CommodityConfig
local function InitConfig()
local dict = {}
LTConfig.CommodityConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('CommodityConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('CommodityConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.CommodityName = TableGetValue(7, 0, index)
cfg.CommodityDesc = TableGetValue(7, 1, index)
cfg.BuyType = TableGetValue(3, 1, index)
cfg.Rank = TableGetValue(3, 2, index)
cfg.Raw = TableGetValue(11, 0, index)
cfg.Num = TableGetValue(11, 1, index)
cfg.CommodityId = TableGetValue(11, 2, index)
cfg.CommodityNum = TableGetValue(11, 3, index)
cfg.CommodityIcon = TableGetValue(7, 2, index)
cfg.Best = TableGetValue(3, 3, index)
return cfg
end
dict.count = 33
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ConditionPushGiftConfig
local function InitConfig()
local dict = {}
LTConfig.ConditionPushGiftConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ConditionPushGiftConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ConditionPushGiftConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.CondRelationType = TableGetValue(3, 1, index)
cfg.Conditions = TableGetValue(11, 0, index)
cfg.CondParas = TableGetValue(15, 0, index)
cfg.ExchangeId = TableGetValue(3, 2, index)
cfg.Priority = TableGetValue(3, 3, index)
return cfg
end
dict.count = 9
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ConsumableConfig
local function InitConfig()
local dict = {}
LTConfig.ConsumableConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ConsumableConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ConsumableConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Hp = TableGetValue(2, 0, index)
cfg.Hunger = TableGetValue(2, 1, index)
cfg.Thirst = TableGetValue(2, 2, index)
cfg.Energy = TableGetValue(2, 3, index)
cfg.Diamond = TableGetValue(2, 4, index)
cfg.ProductId = TableGetValue(3, 1, index)
cfg.ProductNum = TableGetValue(3, 2, index)
cfg.PetHunger = TableGetValue(2, 5, index)
cfg.FuelNum = TableGetValue(3, 3, index)
cfg.SceneId = TableGetValue(3, 4, index)
cfg.Cooldown = TableGetValue(6, 0, index)
cfg.PublicCooldown = TableGetValue(6, 1, index)
cfg.Quality = TableGetValue(3, 5, index)
cfg.StackNumber = TableGetValue(3, 6, index)
cfg.Discard = TableGetValue(1, 0, index)
cfg.ItemType = TableGetValue(2, 6, index)
cfg.SubType = TableGetValue(2, 7, index)
cfg.ItemPicId = TableGetValue(3, 7, index)
cfg.TC = TableGetValue(3, 8, index)
cfg.LootTime = TableGetValue(3, 9, index)
cfg.Description = TableGetValue(7, 0, index)
cfg.TypeName = TableGetValue(7, 1, index)
cfg.RequiredJob = TableGetValue(11, 0, index)
cfg.SingTime = TableGetValue(6, 2, index)
cfg.RequireLevel = TableGetValue(3, 10, index)
cfg.FallEffect = TableGetValue(3, 11, index)
cfg.StayEffect = TableGetValue(3, 12, index)
cfg.CollectFlyEffect = TableGetValue(3, 13, index)
cfg.CollectHitEffect = TableGetValue(3, 14, index)
return cfg
end
dict.count = 38
-- ID常量
-- KeyValue 常量
-- 枚举常量
dict.ItemTypeType = {}
dict.ItemTypeType.Ling = 1
dict.ItemTypeType.Item = 2
dict.ItemTypeType.Consumable = 3
dict.ItemTypeType.Quest = 4
dict.ItemTypeType.Currency = 5
dict.SubTypeType = {}
dict.SubTypeType.Ling1 = 1
dict.SubTypeType.Ling2 = 2
dict.SubTypeType.Ling3 = 3
dict.SubTypeType.Ling4 = 4
dict.SubTypeType.Ling5 = 5
dict.SubTypeType.Other = 6
dict.SubTypeType.Scroll = 7
dict.SubTypeType.Drug = 11
dict.SubTypeType.Money = 12
dict.SubTypeType.BindMoney = 13
dict.SubTypeType.Acer = 14
dict.SubTypeType.Gift = 15
dict.SubTypeType.Rune = 16
dict.SubTypeType.Quest = 17
dict.SubTypeType.Home = 18
dict.SubTypeType.Fashion = 19
dict.SubTypeType.Guild = 20
dict.SubTypeType.Gm = 21
end
InitConfig()
-- ConsumableGiftConfig
local function InitConfig()
local dict = {}
LTConfig.ConsumableGiftConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ConsumableGiftConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ConsumableGiftConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.RegularItemId = TableGetValue(11, 0, index)
cfg.RegularItemNumber = TableGetValue(11, 1, index)
cfg.BindingType = TableGetValue(11, 2, index)
cfg.BindMoney = TableGetValue(3, 1, index)
cfg.Money = TableGetValue(3, 2, index)
cfg.CoinExpected = TableGetValue(3, 3, index)
cfg.CoinFluctuation = TableGetValue(3, 4, index)
cfg.Acer = TableGetValue(3, 5, index)
cfg.WeightedRandomCount = TableGetValue(3, 6, index)
cfg.WeightedRandomItemId = TableGetValue(11, 3, index)
cfg.WeightedRandomItemNumber = TableGetValue(11, 4, index)
cfg.WeightedRandomItemProbability = TableGetValue(14, 0, index)
cfg.IndependentRandomItemId = TableGetValue(11, 5, index)
cfg.IndependentRandomItemNumber = TableGetValue(11, 6, index)
cfg.IndependentRandomItemProbability = TableGetValue(14, 1, index)
return cfg
end
dict.count = 113
-- ID常量
dict.HZWquandui = 37100050
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- CountryCodeConfig
local function InitConfig()
local dict = {}
LTConfig.CountryCodeConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('CountryCodeConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('CountryCodeConfig')
return cfg
end
dict.count = 0
-- ID常量
-- KeyValue 常量
dict.DZ = 'eo-s1'
dict.AO = 'eo-s1'
dict.BJ = 'eo-s1'
dict.BW = 'eo-s1'
dict.BF = 'eo-s1'
dict.BI = 'eo-s1'
dict.CM = 'eo-s1'
dict.CV = 'eo-s1'
dict.CF = 'eo-s1'
dict.TD = 'eo-s1'
dict.KM = 'eo-s1'
dict.CG = 'eo-s1'
dict.DJ = 'eo-s1'
dict.EG = 'eo-s1'
dict.GQ = 'eo-s1'
dict.ER = 'eo-s1'
dict.ET = 'eo-s1'
dict.GA = 'eo-s1'
dict.GM = 'eo-s1'
dict.GH = 'eo-s1'
dict.GN = 'eo-s1'
dict.KE = 'eo-s1'
dict.LS = 'eo-s1'
dict.LR = 'eo-s1'
dict.LY = 'eo-s1'
dict.MG = 'eo-s1'
dict.MW = 'eo-s1'
dict.ML = 'eo-s1'
dict.MR = 'eo-s1'
dict.MU = 'eo-s1'
dict.YT = 'eo-s1'
dict.MA = 'eo-s1'
dict.MZ = 'eo-s1'
dict.NA = 'eo-s1'
dict.NE = 'eo-s1'
dict.NG = 'eo-s1'
dict.RW = 'eo-s1'
dict.SH = 'eo-s1'
dict.ST = 'eo-s1'
dict.SN = 'eo-s1'
dict.SC = 'eo-s1'
dict.SL = 'eo-s1'
dict.SO = 'eo-s1'
dict.ZA = 'eo-s1'
dict.SS = 'eo-s1'
dict.SD = 'eo-s1'
dict.SZ = 'eo-s1'
dict.TG = 'eo-s1'
dict.TN = 'eo-s1'
dict.UG = 'eo-s1'
dict.EH = 'eo-s1'
dict.ZM = 'eo-s1'
dict.ZW = 'eo-s1'
dict.AQ = 's1'
dict.BV = 's1'
dict.TF = 's1'
dict.HM = 's1'
dict.GS = 's1'
dict.AF = 's1'
dict.AM = 's1'
dict.AZ = 's1'
dict.BH = 's1'
dict.BD = 's1'
dict.BT = 's1'
dict.IO = 's1'
dict.BN = 's1'
dict.KH = 's1'
dict.CN = 's1'
dict.CX = 's1'
dict.CY = 's1'
dict.GE = 's1'
dict.HK = 's1'
dict.IN = 's1'
dict.ID = 's1'
dict.IQ = 's1'
dict.IL = 's1'
dict.JP = 's1'
dict.JO = 's1'
dict.KZ = 's1'
dict.KW = 's1'
dict.KG = 's1'
dict.LB = 's1'
dict.MO = 's1'
dict.MY = 's1'
dict.MV = 's1'
dict.MN = 's1'
dict.MM = 's1'
dict.NP = 's1'
dict.OM = 's1'
dict.PK = 's1'
dict.PH = 's1'
dict.QA = 's1'
dict.SA = 's1'
dict.SG = 's1'
dict.LK = 's1'
dict.SY = 's1'
dict.TJ = 's1'
dict.TH = 's1'
dict.TM = 's1'
dict.AE = 's1'
dict.UZ = 's1'
dict.VN = 's1'
dict.YE = 's1'
dict.AL = 'eo-s1'
dict.AD = 'eo-s1'
dict.AT = 'eo-s1'
dict.BY = 'eo-s1'
dict.BE = 'eo-s1'
dict.BA = 'eo-s1'
dict.BG = 'eo-s1'
dict.HR = 'eo-s1'
dict.CZ = 'eo-s1'
dict.DK = 'eo-s1'
dict.EE = 'eo-s1'
dict.FO = 'eo-s1'
dict.FI = 'eo-s1'
dict.FR = 'eo-s1'
dict.DE = 'eo-s1'
dict.GI = 'eo-s1'
dict.GR = 'eo-s1'
dict.GG = 'eo-s1'
dict.HU = 'eo-s1'
dict.IS = 'eo-s1'
dict.IE = 'eo-s1'
dict.IM = 'eo-s1'
dict.IT = 'eo-s1'
dict.JE = 'eo-s1'
dict.LV = 'eo-s1'
dict.LI = 'eo-s1'
dict.LT = 'eo-s1'
dict.LU = 'eo-s1'
dict.MT = 'eo-s1'
dict.MC = 'eo-s1'
dict.ME = 'eo-s1'
dict.NL = 'eo-s1'
dict.NO = 'eo-s1'
dict.PL = 'eo-s1'
dict.PT = 'eo-s1'
dict.RO = 'eo-s1'
dict.RU = 'eo-s1'
dict.SM = 'eo-s1'
dict.RS = 'eo-s1'
dict.SK = 'eo-s1'
dict.SI = 'eo-s1'
dict.ES = 'eo-s1'
dict.SJ = 'eo-s1'
dict.SE = 'eo-s1'
dict.CH = 'eo-s1'
dict.TR = 'eo-s1'
dict.UA = 'eo-s1'
dict.GB = 'eo-s1'
dict.AI = 'us-s1'
dict.AG = 'us-s1'
dict.AW = 'us-s1'
dict.BS = 'us-s1'
dict.BB = 'us-s1'
dict.BZ = 'us-s1'
dict.BM = 'us-s1'
dict.CA = 'us-s1'
dict.KY = 'us-s1'
dict.CR = 'us-s1'
dict.CU = 'us-s1'
dict.DM = 'us-s1'
dict.DO = 'us-s1'
dict.SV = 'us-s1'
dict.GL = 'us-s1'
dict.GD = 'us-s1'
dict.GP = 'us-s1'
dict.GT = 'us-s1'
dict.HT = 'us-s1'
dict.HN = 'us-s1'
dict.JM = 'us-s1'
dict.MQ = 'us-s1'
dict.MX = 'us-s1'
dict.MS = 'us-s1'
dict.NI = 'us-s1'
dict.PA = 'us-s1'
dict.PR = 'us-s1'
dict.KN = 'us-s1'
dict.LC = 'us-s1'
dict.PM = 'us-s1'
dict.VC = 'us-s1'
dict.TT = 'us-s1'
dict.TC = 'us-s1'
dict.US = 'us-s1'
dict.AS = 's1'
dict.AU = 's1'
dict.CK = 's1'
dict.FJ = 's1'
dict.PF = 's1'
dict.GU = 's1'
dict.KI = 's1'
dict.MH = 's1'
dict.NR = 's1'
dict.NC = 's1'
dict.NZ = 's1'
dict.NU = 's1'
dict.NF = 's1'
dict.MP = 's1'
dict.PW = 's1'
dict.PG = 's1'
dict.PN = 's1'
dict.WS = 's1'
dict.SB = 's1'
dict.TK = 's1'
dict.TO = 's1'
dict.TV = 's1'
dict.UM = 's1'
dict.VU = 's1'
dict.WF = 's1'
dict.AR = 'us-s1'
dict.BO = 'us-s1'
dict.BR = 'us-s1'
dict.CL = 'us-s1'
dict.CO = 'us-s1'
dict.EC = 'us-s1'
dict.GF = 'us-s1'
dict.GY = 'us-s1'
dict.PY = 'us-s1'
dict.PE = 'us-s1'
dict.SR = 'us-s1'
dict.UY = 'us-s1'
dict.VE = 'us-s1'
-- 枚举常量
end
InitConfig()
-- CreationConfig
local function InitConfig()
local dict = {}
LTConfig.CreationConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('CreationConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('CreationConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.EffectTarget = TableGetValue(3, 1, index)
cfg.FixPositionEffect = TableGetValue(3, 2, index)
cfg.Time = TableGetValue(6, 0, index)
cfg.FlySpeed = TableGetValue(6, 1, index)
cfg.IsClientCollide = TableGetValue(1, 0, index)
cfg.DelayTime = TableGetValue(6, 2, index)
cfg.Loop = TableGetValue(3, 3, index)
cfg.LoopIntervalTime = TableGetValue(6, 3, index)
cfg.DelayDamageMulti = TableGetValue(1, 1, index)
cfg.HurtNumber = TableGetValue(3, 4, index)
cfg.HurtShareStartNumber = TableGetValue(3, 5, index)
cfg.DelayHurtTemplate = TableGetValue(3, 6, index)
cfg.Orbit = TableGetValue(3, 7, index)
cfg.OnlyOnLand = TableGetValue(1, 2, index)
cfg.DetectRadius = TableGetValue(6, 4, index)
cfg.DetectArea = TableGetValue(8, 0, index)
cfg.TriggerNoDestroy = TableGetValue(1, 3, index)
cfg.TriggerNumber = TableGetValue(3, 8, index)
cfg.OrbitCreationTemplate = TableGetValue(11, 0, index)
cfg.OrbitCreationAngle = TableGetValue(14, 0, index)
cfg.OrbitCreationInitialOffset = TableGetValue(16, 0, index)
cfg.OrbitCreationDelayTime = TableGetValue(14, 1, index)
cfg.OrbitCreationLoop = TableGetValue(3, 9, index)
cfg.OrbitCreationLoopIntervalTime = TableGetValue(6, 5, index)
cfg.TriggerTime = TableGetValue(3, 10, index)
cfg.TriggerIntervalTime = TableGetValue(6, 6, index)
cfg.IsTriggerLoop = TableGetValue(1, 4, index)
cfg.FoliageAnimationSpeed = TableGetValue(6, 7, index)
cfg.SceneDestroyCount = TableGetValue(3, 11, index)
cfg.NoBreakAction = TableGetValue(1, 5, index)
cfg.ClientChildEffectId = TableGetValue(11, 1, index)
cfg.ClientChildEffectDelayTime = TableGetValue(14, 2, index)
cfg.ClientChildEffectAngle = TableGetValue(14, 3, index)
cfg.ClientChildEffectOffset = TableGetValue(16, 1, index)
cfg.ClientChildEffectEndOffset = TableGetValue(16, 2, index)
cfg.ClientChildEffectTime = TableGetValue(6, 8, index)
cfg.LinkTarget = TableGetValue(1, 6, index)
cfg.LinkEffectId = TableGetValue(3, 12, index)
cfg.DisappearOnCasterDeath = TableGetValue(1, 7, index)
cfg.HaveAoi = TableGetValue(1, 8, index)
return cfg
end
dict.count = 256
-- ID常量
dict.LevelHurt = 56000095
dict.NormalAttack = 56820010
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- DestructibleObjConfig
local function InitConfig()
local dict = {}
LTConfig.DestructibleObjConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('DestructibleObjConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('DestructibleObjConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.Type = TableGetValue(3, 1, index)
cfg.ObjMod = TableGetValue(7, 1, index)
cfg.ObjRenderer = TableGetValue(7, 2, index)
cfg.GatherHp = TableGetValue(3, 2, index)
cfg.ObjXLen = TableGetValue(6, 0, index)
cfg.ObjZLen = TableGetValue(6, 1, index)
cfg.ObjAct = TableGetValue(7, 3, index)
cfg.LootId = TableGetValue(2, 0, index)
cfg.Exp = TableGetValue(3, 3, index)
cfg.DestructEffect = TableGetValue(3, 4, index)
cfg.CuttedDisappear = TableGetValue(7, 4, index)
cfg.DisappearTime = TableGetValue(6, 2, index)
return cfg
end
dict.count = 5
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- DetonatorConfig
local function InitConfig()
local dict = {}
LTConfig.DetonatorConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('DetonatorConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('DetonatorConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Event = TableGetValue(3, 1, index)
cfg.Target = TableGetValue(3, 2, index)
cfg.Probability = TableGetValue(6, 0, index)
cfg.Cooldown = TableGetValue(6, 1, index)
cfg.LifeRateLess = TableGetValue(6, 2, index)
cfg.WeekStartTime = TableGetValue(3, 3, index)
cfg.WeekEndTime = TableGetValue(3, 4, index)
cfg.IsDeadly = TableGetValue(1, 0, index)
cfg.BuffRate = TableGetValue(6, 3, index)
cfg.BuffId = TableGetValue(3, 5, index)
cfg.BuffTime = TableGetValue(6, 4, index)
cfg.HurtId = TableGetValue(3, 6, index)
cfg.BombId = TableGetValue(3, 7, index)
cfg.AddEp = TableGetValue(3, 8, index)
cfg.AddHp = TableGetValue(6, 5, index)
cfg.CreationNumber = TableGetValue(3, 9, index)
cfg.CreationTemplate = TableGetValue(11, 0, index)
cfg.CreationDelayTime = TableGetValue(14, 0, index)
cfg.CreationAngle = TableGetValue(14, 1, index)
cfg.CreationInitialOffset = TableGetValue(16, 0, index)
cfg.RandomRadius = TableGetValue(14, 2, index)
cfg.RuneNumber = TableGetValue(3, 10, index)
cfg.RuneTemplate = TableGetValue(11, 1, index)
cfg.RuneDelayTime = TableGetValue(14, 3, index)
cfg.RuneAngle = TableGetValue(14, 4, index)
cfg.RuneInitialOffset = TableGetValue(16, 1, index)
cfg.RuneRandomRadius = TableGetValue(14, 5, index)
return cfg
end
dict.count = 47
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- DialogConfig
local function InitConfig()
local dict = {}
LTConfig.DialogConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('DialogConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('DialogConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Type = TableGetValue(3, 1, index)
cfg.Message = TableGetValue(7, 0, index)
cfg.IsPlayer = TableGetValue(3, 2, index)
cfg.LeftHeadImageID = TableGetValue(7, 1, index)
cfg.ImageEffect = TableGetValue(7, 2, index)
cfg.LeftName = TableGetValue(7, 3, index)
cfg.NextDialog = TableGetValue(3, 3, index)
cfg.ClosesDialog = TableGetValue(1, 0, index)
cfg.DialogStayTime = TableGetValue(6, 0, index)
cfg.HideCover = TableGetValue(1, 1, index)
cfg.IsHideUIWhenClose = TableGetValue(1, 2, index)
cfg.Reply = TableGetValue(15, 0, index)
cfg.IsEmergencyDialog = TableGetValue(1, 3, index)
cfg.NextAction = TableGetValue(7, 4, index)
cfg.CurrAction = TableGetValue(7, 5, index)
cfg.JobDialog = TableGetValue(11, 0, index)
cfg.DialogBranchs = TableGetValue(11, 1, index)
cfg.DialogBranchsText = TableGetValue(15, 1, index)
return cfg
end
dict.count = 40
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- DeadTipsConfig
local function InitConfig()
local dict = {}
LTConfig.DeadTipsConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('DeadTipsConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('DeadTipsConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.TipsPicture1 = TableGetValue(7, 0, index)
cfg.Language1 = TableGetValue(7, 1, index)
cfg.TipsPicture2 = TableGetValue(7, 2, index)
cfg.Language2 = TableGetValue(7, 3, index)
cfg.TipsPicture3 = TableGetValue(7, 4, index)
cfg.Language3 = TableGetValue(7, 5, index)
return cfg
end
dict.count = 3
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- EffectConfig
local function InitConfig()
local dict = {}
LTConfig.EffectConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('EffectConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('EffectConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Description = TableGetValue(7, 0, index)
cfg.PackageName = TableGetValue(7, 1, index)
cfg.SrcName = TableGetValue(7, 2, index)
cfg.BindBone = TableGetValue(7, 3, index)
cfg.Time = TableGetValue(6, 0, index)
cfg.DelayEffect = TableGetValue(7, 4, index)
cfg.EffectCompleteId = TableGetValue(3, 1, index)
cfg.StartOffset = TableGetValue(8, 0, index)
cfg.OnlyUseBonePosition = TableGetValue(1, 0, index)
cfg.OnlyUseBonePositionForever = TableGetValue(1, 1, index)
cfg.UseBoneRotation = TableGetValue(1, 2, index)
cfg.NotUseUserRotation = TableGetValue(1, 3, index)
cfg.EndOffset = TableGetValue(8, 1, index)
cfg.StopForSkillState = TableGetValue(1, 4, index)
cfg.DestroyOnCasterDeath = TableGetValue(1, 5, index)
cfg.DeathOnPlay = TableGetValue(1, 6, index)
cfg.PlayForMaxForce = TableGetValue(1, 7, index)
cfg.IsToLand = TableGetValue(1, 8, index)
cfg.FadeOutTime = TableGetValue(6, 1, index)
cfg.DelayEffectTime = TableGetValue(14, 0, index)
cfg.DelayEffectId = TableGetValue(11, 0, index)
cfg.TriggerEffectId = TableGetValue(11, 1, index)
cfg.ResistTriggerEffectId = TableGetValue(11, 2, index)
cfg.TriggerType = TableGetValue(3, 2, index)
cfg.IsToLandAndNoFloor = TableGetValue(1, 9, index)
cfg.DetectRadius = TableGetValue(6, 2, index)
cfg.DetectArea = TableGetValue(8, 2, index)
cfg.TriggerNoDestroy = TableGetValue(1, 10, index)
cfg.ShakeType = TableGetValue(15, 0, index)
cfg.CameraShakeId = TableGetValue(3, 3, index)
cfg.SlowFactor = TableGetValue(14, 1, index)
cfg.IsAllHide = TableGetValue(1, 11, index)
cfg.UserAlphaSet = TableGetValue(14, 2, index)
cfg.SizeRes = TableGetValue(11, 3, index)
cfg.MaterialEffect = TableGetValue(11, 4, index)
cfg.GroundMaterialEffect = TableGetValue(11, 5, index)
cfg.WeatherEffect = TableGetValue(11, 6, index)
cfg.CloseUnitEffects = TableGetValue(11, 7, index)
cfg.AnimateableName = TableGetValue(15, 1, index)
cfg.AnimationName = TableGetValue(7, 5, index)
cfg.AddUserNameId = TableGetValue(1, 12, index)
cfg.AnimationScaleTime = TableGetValue(6, 3, index)
cfg.CameraBulr = TableGetValue(14, 3, index)
cfg.RenderAniName = TableGetValue(7, 6, index)
cfg.MaterialIndex = TableGetValue(3, 4, index)
cfg.DeletMaterial = TableGetValue(7, 7, index)
cfg.DeleteMainMaterial = TableGetValue(1, 13, index)
cfg.AddMaterial = TableGetValue(7, 8, index)
cfg.AddMaterialChangeTexture = TableGetValue(1, 14, index)
cfg.IsDeletMaterial = TableGetValue(1, 15, index)
cfg.IsMainRender = TableGetValue(1, 16, index)
cfg.CameraEffect = TableGetValue(3, 5, index)
cfg.IsModel = TableGetValue(1, 17, index)
cfg.IsUiEffect = TableGetValue(1, 18, index)
cfg.ViewModel = TableGetValue(3, 6, index)
cfg.ViewDistance = TableGetValue(3, 7, index)
cfg.OtherPlayerEffectId = TableGetValue(3, 8, index)
cfg.OtherPlayerEffectName = TableGetValue(7, 9, index)
cfg.MinionEffectId = TableGetValue(3, 9, index)
cfg.CampPlayerEffectName = TableGetValue(7, 10, index)
cfg.CampPlayerEffectId = TableGetValue(3, 10, index)
cfg.BankName = TableGetValue(7, 11, index)
cfg.SoundKey = TableGetValue(7, 12, index)
cfg.SoundType = TableGetValue(3, 11, index)
cfg.MovingSoundOn = TableGetValue(1, 19, index)
cfg.VolControl = TableGetValue(6, 4, index)
cfg.MotionBlur = TableGetValue(15, 2, index)
cfg.SoundEffectParm = TableGetValue(3, 12, index)
return cfg
end
dict.count = 1715
-- ID常量
dict.TeleportMateria = 53100940
dict.ShieldStart = 53101164
dict.ShieldShutDown = 53101166
dict.SlowMotion = 53100597
dict.ArmorBroken = 53100222
dict.FearFactorEffect = 53100960
dict.ObjectNone = 53600003
dict.ObjectEnemy = 53600004
dict.ObjectUs = 53600005
dict.ObjectLocked = 53600006
dict.Cube = 53100236
dict.Sphere = 53100237
dict.HealPotionFlyEffect = 53100247
dict.HealPotionHitEffect = 53100248
dict.CoinFall = 53100458
dict.CoinRotate = 53100459
dict.CoinCollectFly = 53100460
dict.CoinCollectHit = 53100461
dict.LootFlyEffect = 53100469
dict.TouchScreen = 53100506
dict.fubenxunlu = 53100542
dict.EnemyFindTarget = 53100543
dict.ScreenHint = 53100551
dict.RotateArrow = 53100587
dict.LevelUp = 53100629
dict.fubenxunlu2 = 53100656
dict.HiddenEffect = 53100666
dict.RaidSelectSandbox = 53100669
dict.NpcSelectedCircle = 53100731
dict.TeleportStart = 53100947
dict.TeleportEnd = 53100948
dict.NormalGuideDirection = 53100972
dict.LootHitEffect = 53700020
dict.SelectedEnemyCampEffect = 53700038
dict.SelectedOurCampEffect = 53700043
dict.SelectedOurCampEffect1 = 53700044
dict.SelectedEnemyCampEffect1 = 53700045
dict.NpcFlash = 53100945
dict.saomiao60 = 53201662
dict.saomiao90 = 53201663
dict.saomiao120 = 53201664
dict.saomiao360 = 53201667
dict.CloseShieldEffect = 53201873
dict.LoginGlass = 53300242
dict.LoginGlassBroken = 53300243
dict.MiFeng1 = 53300245
dict.MiFeng2 = 53300246
dict.MiFeng3 = 53300247
dict.MiFeng4 = 53300248
dict.MiFeng5 = 53300249
dict.EnemyHiddenEffect = 53300270
dict.ObserveSelectEffect = 53300356
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- EnemyConfig
local function InitConfig()
local dict = {}
LTConfig.EnemyConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('EnemyConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('EnemyConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.UnitCost = TableGetValue(6, 0, index)
cfg.MaxNum = TableGetValue(3, 1, index)
cfg.EntityType = TableGetValue(2, 0, index)
cfg.EnemyClassType = TableGetValue(3, 2, index)
cfg.FakePetId = TableGetValue(3, 3, index)
cfg.FollowDistance = TableGetValue(6, 1, index)
cfg.PetIcon = TableGetValue(7, 1, index)
cfg.PetTrait = TableGetValue(7, 2, index)
cfg.PetQuality = TableGetValue(7, 3, index)
cfg.PetGenre = TableGetValue(7, 4, index)
cfg.PetTaskProb = TableGetValue(3, 4, index)
cfg.UnitSelect = TableGetValue(3, 5, index)
cfg.LockTargetPreference = TableGetValue(11, 0, index)
cfg.Camp = TableGetValue(3, 6, index)
cfg.AlertScope = TableGetValue(6, 2, index)
cfg.GeneralModelId = TableGetValue(3, 7, index)
cfg.OpIcon = TableGetValue(7, 5, index)
cfg.ObjRange = TableGetValue(6, 3, index)
cfg.JobStateId = TableGetValue(3, 8, index)
cfg.EquipList = TableGetValue(7, 6, index)
cfg.BehaviourId = TableGetValue(3, 9, index)
cfg.BehaviourTreeName = TableGetValue(7, 7, index)
cfg.ClientBehaviourTreeName = TableGetValue(7, 8, index)
cfg.WalkSpeed = TableGetValue(6, 4, index)
cfg.RunSpeed = TableGetValue(6, 5, index)
cfg.Dam = TableGetValue(6, 6, index)
cfg.MagDam = TableGetValue(6, 7, index)
cfg.PhyDef = TableGetValue(6, 8, index)
cfg.MagDef = TableGetValue(6, 9, index)
cfg.Hp = TableGetValue(6, 10, index)
cfg.Mp = TableGetValue(6, 11, index)
cfg.AP = TableGetValue(6, 12, index)
cfg.SkillLevelRatio = TableGetValue(6, 13, index)
cfg.CommonAttack = TableGetValue(3, 10, index)
cfg.BuildingAttack = TableGetValue(3, 11, index)
cfg.AttackDelayTime = TableGetValue(6, 14, index)
cfg.AttackSpeed = TableGetValue(6, 15, index)
cfg.Range = TableGetValue(6, 16, index)
cfg.EffectDelayTime = TableGetValue(14, 0, index)
cfg.EffectId = TableGetValue(11, 1, index)
cfg.FlyEffect = TableGetValue(3, 12, index)
cfg.FlySpeed = TableGetValue(6, 17, index)
cfg.FlyHeightRate = TableGetValue(6, 18, index)
cfg.DetonatorID = TableGetValue(11, 2, index)
cfg.FirstSkill = TableGetValue(3, 13, index)
cfg.SecondSkill = TableGetValue(3, 14, index)
cfg.ThirdSkill = TableGetValue(3, 15, index)
cfg.PassiveSkill = TableGetValue(11, 3, index)
cfg.PerDropBlood = TableGetValue(6, 19, index)
cfg.EnemyRadiusServer = TableGetValue(6, 20, index)
cfg.Hardness = TableGetValue(3, 16, index)
cfg.Mass = TableGetValue(3, 17, index)
cfg.IsBoss = TableGetValue(3, 18, index)
cfg.CritR = TableGetValue(6, 21, index)
cfg.CritDamR = TableGetValue(6, 22, index)
cfg.AntiCritR = TableGetValue(6, 23, index)
cfg.CritDamReduce = TableGetValue(6, 24, index)
cfg.HitR = TableGetValue(6, 25, index)
cfg.DodgeR = TableGetValue(6, 26, index)
cfg.ShowNameBar = TableGetValue(1, 0, index)
cfg.ShowHPBar = TableGetValue(1, 1, index)
cfg.ShowHPBarUnderAttack = TableGetValue(1, 2, index)
cfg.CanChoose = TableGetValue(1, 3, index)
cfg.FontInvisible = TableGetValue(1, 4, index)
cfg.IsShowBattleSign = TableGetValue(1, 5, index)
cfg.ImmuneFly = TableGetValue(1, 6, index)
cfg.ImmuneRotationEffect = TableGetValue(1, 7, index)
cfg.RebirthTime = TableGetValue(6, 27, index)
cfg.DelayDieTime = TableGetValue(6, 28, index)
cfg.OnDeadSkillId = TableGetValue(3, 19, index)
cfg.RecoverLoot = TableGetValue(3, 20, index)
cfg.RecoverLootDeadProbability = TableGetValue(6, 29, index)
cfg.IsUseThreatList = TableGetValue(1, 8, index)
cfg.ThreatRate = TableGetValue(6, 30, index)
cfg.EnemyOccurId = TableGetValue(3, 21, index)
cfg.Chat = TableGetValue(3, 22, index)
cfg.OnBirthSkillId = TableGetValue(3, 23, index)
cfg.HpBarNum = TableGetValue(3, 24, index)
cfg.HpBarOffset = TableGetValue(10, 0, index)
cfg.IsHideHpBar = TableGetValue(1, 9, index)
cfg.SuperArmor = TableGetValue(6, 31, index)
cfg.SuperArmorRecoverTime = TableGetValue(6, 32, index)
cfg.Type = TableGetValue(2, 1, index)
cfg.SonEnemyId = TableGetValue(3, 25, index)
cfg.ActiveAction = TableGetValue(3, 26, index)
cfg.ActiveDelayTime = TableGetValue(6, 33, index)
cfg.DetectRadius = TableGetValue(6, 34, index)
cfg.DetectAngle = TableGetValue(6, 35, index)
cfg.NameColor = TableGetValue(3, 27, index)
cfg.SuperArmorEffectRange = TableGetValue(6, 36, index)
cfg.LootOnPlayer = TableGetValue(1, 10, index)
cfg.BossPortrait = TableGetValue(3, 28, index)
cfg.Level = TableGetValue(2, 2, index)
cfg.Target = TableGetValue(7, 9, index)
cfg.ActionGroupId = TableGetValue(3, 29, index)
cfg.EnemyIndicatorType = TableGetValue(3, 30, index)
cfg.ResistType = TableGetValue(3, 31, index)
cfg.ShowAllyHPBar = TableGetValue(1, 11, index)
cfg.EliteEnemyId = TableGetValue(3, 32, index)
cfg.ShootTolerance = TableGetValue(6, 37, index)
cfg.StrengthGrade = TableGetValue(3, 33, index)
cfg.TrapSkill = TableGetValue(3, 34, index)
cfg.CostMax = TableGetValue(3, 35, index)
cfg.CostRecovery = TableGetValue(6, 38, index)
cfg.HandCardAmount = TableGetValue(3, 36, index)
return cfg
end
dict.count = 582
-- ID常量
dict.ProtectTree = 40100048
dict.BattleGeneral = 40100056
dict.BattleTower = 40100057
dict.HZW1 = 40650016
dict.HZW2 = 40650017
dict.HZW3 = 40650018
dict.HZW4 = 40650019
dict.MiFengFang = 40550042
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- EnemyAIConfig
local function InitConfig()
local dict = {}
LTConfig.EnemyAIConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('EnemyAIConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('EnemyAIConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Ai = TableGetValue(3, 1, index)
cfg.ThinkTime = TableGetValue(6, 0, index)
cfg.RandomThinkTime = TableGetValue(6, 1, index)
cfg.ViewRadius = TableGetValue(6, 2, index)
cfg.DirtyViewRadius = TableGetValue(6, 3, index)
cfg.LeaveViewRadius = TableGetValue(6, 4, index)
cfg.RunAwayRadius = TableGetValue(6, 5, index)
cfg.OutFieldRange = TableGetValue(6, 6, index)
cfg.ClearTargetInRaidByViewRadius = TableGetValue(1, 0, index)
cfg.SneakRadius = TableGetValue(6, 7, index)
cfg.StartBattleActionTime = TableGetValue(6, 8, index)
cfg.IsTurnAfter = TableGetValue(1, 1, index)
cfg.EndBattleActionTime = TableGetValue(6, 9, index)
cfg.KeepEndBattleAction = TableGetValue(1, 2, index)
cfg.FirstSkillWeight = TableGetValue(6, 10, index)
cfg.SecondSkillWeight = TableGetValue(6, 11, index)
cfg.ThirdSkillWeight = TableGetValue(6, 12, index)
cfg.PatrolRadius = TableGetValue(6, 13, index)
cfg.PatrolSpeed = TableGetValue(6, 14, index)
cfg.PatrolTime = TableGetValue(6, 15, index)
cfg.IdleAction = TableGetValue(3, 2, index)
cfg.IdleActionIntervalMin = TableGetValue(6, 16, index)
cfg.IdleActionIntervalMax = TableGetValue(6, 17, index)
cfg.DullTime = TableGetValue(6, 18, index)
cfg.RoomAfterBattle = TableGetValue(7, 0, index)
cfg.PursueRadius = TableGetValue(6, 19, index)
cfg.ResetBornPos = TableGetValue(1, 3, index)
cfg.HomingSpeed = TableGetValue(6, 20, index)
cfg.ViewAllCamp = TableGetValue(1, 4, index)
cfg.NoFaceAfterMove = TableGetValue(1, 5, index)
return cfg
end
dict.count = 78
-- ID常量
dict.TauntAI = 71100142
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- EquipConfig
local function InitConfig()
local dict = {}
LTConfig.EquipConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('EquipConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('EquipConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Durable = TableGetValue(3, 1, index)
cfg.Hp = TableGetValue(2, 0, index)
cfg.Attack = TableGetValue(2, 1, index)
cfg.MagicAttack = TableGetValue(2, 2, index)
cfg.Defence = TableGetValue(2, 3, index)
cfg.MagicDefence = TableGetValue(2, 4, index)
cfg.Weight = TableGetValue(2, 5, index)
cfg.Weight_1_0_51 = TableGetValue(11, 0, index)
cfg.Weight_1_0_21 = TableGetValue(2, 6, index)
cfg.Weight_1_0_17 = TableGetValue(2, 7, index)
cfg.GatherAttack = TableGetValue(2, 8, index)
cfg.MoveSpeed = TableGetValue(6, 0, index)
cfg.ActionEquipId = TableGetValue(3, 2, index)
cfg.SkillId = TableGetValue(3, 3, index)
cfg.CutGrassSkillId = TableGetValue(3, 4, index)
cfg.AttackAudios = TableGetValue(7, 0, index)
cfg.UIActionId = TableGetValue(3, 5, index)
cfg.UIAttackActionId = TableGetValue(11, 1, index)
cfg.ShowActionTimes = TableGetValue(3, 6, index)
return cfg
end
dict.count = 104
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ErrorCodeConfig
local function InitConfig()
local dict = {}
LTConfig.ErrorCodeConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ErrorCodeConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ErrorCodeConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.LanguageId = TableGetValue(3, 1, index)
return cfg
end
dict.count = 79
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ExamConfig
local function InitConfig()
local dict = {}
LTConfig.ExamConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ExamConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ExamConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Question = TableGetValue(7, 0, index)
cfg.RightAnswer = TableGetValue(7, 1, index)
cfg.WrongAnswer1 = TableGetValue(7, 2, index)
cfg.WrongAnswer2 = TableGetValue(7, 3, index)
cfg.WrongAnswer3 = TableGetValue(7, 4, index)
return cfg
end
dict.count = 10
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ExpressionConfig
local function InitConfig()
local dict = {}
LTConfig.ExpressionConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ExpressionConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ExpressionConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.TypeId = TableGetValue(3, 1, index)
cfg.ModelId = TableGetValue(7, 0, index)
cfg.LeftEyeModel = TableGetValue(7, 1, index)
cfg.LeftEyeFrame = TableGetValue(11, 0, index)
cfg.LeftEyeFrameData = TableGetValue(11, 1, index)
cfg.RightEyeModel = TableGetValue(7, 2, index)
cfg.RightEyeFrame = TableGetValue(11, 2, index)
cfg.RightEyeFrameData = TableGetValue(11, 3, index)
cfg.MouthModel = TableGetValue(7, 3, index)
cfg.MouthFrame = TableGetValue(11, 4, index)
cfg.MouthFrameData = TableGetValue(11, 5, index)
return cfg
end
dict.count = 2
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ExpressionFrameConfig
local function InitConfig()
local dict = {}
LTConfig.ExpressionFrameConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ExpressionFrameConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ExpressionFrameConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Texture = TableGetValue(7, 0, index)
cfg.uvOffset = TableGetValue(14, 0, index)
cfg.uvTiling = TableGetValue(14, 1, index)
return cfg
end
dict.count = 18
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- EventConfig
local function InitConfig()
local dict = {}
LTConfig.EventConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('EventConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('EventConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.XPos = TableGetValue(7, 0, index)
cfg.ZPos = TableGetValue(7, 1, index)
cfg.TriggerType = TableGetValue(3, 1, index)
cfg.TriggerValue = TableGetValue(7, 2, index)
cfg.RobotLevel = TableGetValue(11, 0, index)
cfg.Radius = TableGetValue(6, 0, index)
cfg.RobotGroup = TableGetValue(11, 1, index)
cfg.ZombieValue = TableGetValue(11, 2, index)
cfg.BuildingRustGroup = TableGetValue(11, 3, index)
cfg.RandomStart = TableGetValue(7, 3, index)
cfg.RandomEnd = TableGetValue(7, 4, index)
return cfg
end
dict.count = 5
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ExchangeConfig
local function InitConfig()
local dict = {}
LTConfig.ExchangeConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ExchangeConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ExchangeConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Type = TableGetValue(3, 1, index)
cfg.IsLottery = TableGetValue(3, 2, index)
cfg.IsGiveaway = TableGetValue(3, 3, index)
cfg.GiveawayNum = TableGetValue(3, 4, index)
cfg.LotteryBoxShow = TableGetValue(3, 5, index)
cfg.Productid = TableGetValue(7, 0, index)
cfg.Dollar = TableGetValue(6, 0, index)
cfg.Golddoller = TableGetValue(3, 6, index)
cfg.Best = TableGetValue(3, 7, index)
cfg.Timetype = TableGetValue(3, 8, index)
cfg.Start = TableGetValue(7, 1, index)
cfg.End = TableGetValue(7, 2, index)
cfg.BuyTimes = TableGetValue(3, 9, index)
cfg.MonthlyTime = TableGetValue(3, 10, index)
cfg.Time = TableGetValue(3, 11, index)
cfg.Item = TableGetValue(7, 3, index)
cfg.Price = TableGetValue(7, 4, index)
cfg.SaleOff = TableGetValue(7, 5, index)
cfg.GoodsType = TableGetValue(3, 12, index)
cfg.GoodsNameBg = TableGetValue(3, 13, index)
cfg.Order = TableGetValue(3, 14, index)
cfg.Percent = TableGetValue(3, 15, index)
cfg.IconType = TableGetValue(3, 16, index)
cfg.BigImage = TableGetValue(7, 6, index)
cfg.Image = TableGetValue(7, 7, index)
cfg.MainUIIcon = TableGetValue(7, 8, index)
cfg.Group = TableGetValue(3, 17, index)
cfg.Forwardgift = TableGetValue(3, 18, index)
cfg.Nextgift = TableGetValue(3, 19, index)
cfg.Popup = TableGetValue(3, 20, index)
cfg.Name = TableGetValue(7, 9, index)
cfg.MiniName = TableGetValue(7, 10, index)
cfg.ModelName = TableGetValue(7, 11, index)
cfg.Mail = TableGetValue(3, 21, index)
cfg.PopupImage = TableGetValue(7, 12, index)
cfg.Md5V3 = TableGetValue(7, 13, index)
cfg.Condition = TableGetValue(7, 14, index)
cfg.GiftMail = TableGetValue(3, 22, index)
cfg.GiftMailName = TableGetValue(3, 23, index)
cfg.Description = TableGetValue(7, 15, index)
cfg.Description2 = TableGetValue(7, 16, index)
cfg.ProbDescription = TableGetValue(7, 17, index)
cfg.Message = TableGetValue(3, 24, index)
cfg.Count = TableGetValue(3, 25, index)
cfg.Reward = TableGetValue(3, 26, index)
cfg.Preference = TableGetValue(3, 27, index)
cfg.OnSale = TableGetValue(3, 28, index)
cfg.Bagtype = TableGetValue(3, 29, index)
cfg.Platform = TableGetValue(3, 30, index)
cfg.CellType = TableGetValue(3, 31, index)
cfg.Version = TableGetValue(7, 18, index)
cfg.MessagePlat = TableGetValue(3, 32, index)
cfg.SendMail = TableGetValue(3, 33, index)
cfg.Sales = TableGetValue(3, 34, index)
cfg.SaleServer = TableGetValue(3, 35, index)
cfg.ForwardProductId = TableGetValue(3, 36, index)
cfg.Equipment = TableGetValue(3, 37, index)
cfg.ItemPreview = TableGetValue(7, 19, index)
cfg.Rare = TableGetValue(7, 20, index)
cfg.LootId = TableGetValue(3, 38, index)
cfg.Explain = TableGetValue(7, 21, index)
cfg.ModelDisplay = TableGetValue(3, 39, index)
cfg.BuyButtonText = TableGetValue(7, 22, index)
cfg.EnterAudio = TableGetValue(7, 23, index)
return cfg
end
dict.count = 208
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- FurnitureConfig
local function InitConfig()
local dict = {}
LTConfig.FurnitureConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('FurnitureConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('FurnitureConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Desc = TableGetValue(7, 0, index)
cfg.ObjMod = TableGetValue(7, 1, index)
cfg.ObjBrokenMod = TableGetValue(7, 2, index)
cfg.ObjDestroyMod = TableGetValue(7, 3, index)
cfg.ObjIcon = TableGetValue(7, 4, index)
cfg.RepairIcon = TableGetValue(7, 5, index)
cfg.UIIcon = TableGetValue(7, 6, index)
cfg.ButtonText = TableGetValue(7, 7, index)
cfg.MiniMapIcon = TableGetValue(7, 8, index)
cfg.MiniMapIconOrder = TableGetValue(2, 0, index)
cfg.OpIcon = TableGetValue(7, 9, index)
cfg.ObjRange = TableGetValue(6, 0, index)
cfg.OpCircleDiameter = TableGetValue(6, 1, index)
cfg.OpCond = TableGetValue(7, 10, index)
cfg.ObjAct = TableGetValue(7, 11, index)
cfg.PlayerAct = TableGetValue(7, 12, index)
cfg.OpAudio = TableGetValue(7, 13, index)
cfg.PlaceAudio = TableGetValue(7, 14, index)
cfg.PlaceCond = TableGetValue(7, 15, index)
cfg.Weight = TableGetValue(3, 1, index)
cfg.Weight_1_0_51 = TableGetValue(3, 2, index)
cfg.Formula = TableGetValue(11, 0, index)
cfg.RawUplimit = TableGetValue(3, 3, index)
cfg.SupportUplimit = TableGetValue(3, 4, index)
cfg.ProductUplimit = TableGetValue(3, 5, index)
cfg.UpgradeStuff = TableGetValue(7, 16, index)
cfg.UpgradeTime = TableGetValue(3, 6, index)
cfg.NextLevelId = TableGetValue(3, 7, index)
cfg.BuildingHeight = TableGetValue(6, 2, index)
cfg.Length = TableGetValue(3, 8, index)
cfg.Width = TableGetValue(3, 9, index)
cfg.MaxNum = TableGetValue(2, 1, index)
cfg.UpspringAction = TableGetValue(7, 17, index)
cfg.CollisionType = TableGetValue(2, 2, index)
cfg.CollisionRadius = TableGetValue(6, 3, index)
cfg.OffsetX = TableGetValue(6, 4, index)
cfg.OffsetZ = TableGetValue(6, 5, index)
cfg.CollisionX = TableGetValue(6, 6, index)
cfg.CollisionZ = TableGetValue(6, 7, index)
cfg.DisLeft = TableGetValue(6, 8, index)
cfg.DisRight = TableGetValue(6, 9, index)
cfg.IsBornBuilt = TableGetValue(2, 3, index)
cfg.BornPos = TableGetValue(7, 18, index)
cfg.CanRetrieve = TableGetValue(1, 0, index)
cfg.IsDoor = TableGetValue(1, 1, index)
cfg.OpenDoorRadius = TableGetValue(6, 10, index)
cfg.OpenDoorAnimation = TableGetValue(7, 19, index)
cfg.CloseDoorAnimation = TableGetValue(7, 20, index)
cfg.InteractPara = TableGetValue(3, 10, index)
cfg.EnemyAttackAble = TableGetValue(1, 2, index)
cfg.PlayerAttackAble = TableGetValue(1, 3, index)
cfg.Durability = TableGetValue(3, 11, index)
cfg.FixMaterial = TableGetValue(7, 21, index)
cfg.FixPercent = TableGetValue(6, 11, index)
cfg.RemoveCollision = TableGetValue(1, 4, index)
cfg.HurtAction = TableGetValue(7, 22, index)
cfg.BuildingCond = TableGetValue(7, 23, index)
cfg.BuildingConsume = TableGetValue(7, 24, index)
cfg.HurtedPercent = TableGetValue(6, 12, index)
cfg.HurtedEffect = TableGetValue(7, 25, index)
cfg.VehicleId = TableGetValue(3, 12, index)
cfg.StopWorkingPercent = TableGetValue(6, 13, index)
cfg.FuelIcon = TableGetValue(7, 26, index)
cfg.IsForceGuide = TableGetValue(3, 13, index)
return cfg
end
dict.count = 39
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- FurnitureFormulaConfig
local function InitConfig()
local dict = {}
LTConfig.FurnitureFormulaConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('FurnitureFormulaConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('FurnitureFormulaConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Raw = TableGetValue(3, 1, index)
cfg.Num = TableGetValue(3, 2, index)
cfg.Raw2 = TableGetValue(3, 3, index)
cfg.Num2 = TableGetValue(3, 4, index)
cfg.Raw3 = TableGetValue(3, 5, index)
cfg.Num3 = TableGetValue(3, 6, index)
cfg.Raw4 = TableGetValue(3, 7, index)
cfg.Num4 = TableGetValue(3, 8, index)
cfg.Support = TableGetValue(3, 9, index)
cfg.SupportNum = TableGetValue(3, 10, index)
cfg.ProductId = TableGetValue(3, 11, index)
cfg.Prob = TableGetValue(3, 12, index)
cfg.ProductNum = TableGetValue(3, 13, index)
cfg.ProductId2 = TableGetValue(3, 14, index)
cfg.Prob2 = TableGetValue(3, 15, index)
cfg.ProductNum2 = TableGetValue(3, 16, index)
cfg.ProductId3 = TableGetValue(3, 17, index)
cfg.Prob3 = TableGetValue(3, 18, index)
cfg.ProductNum3 = TableGetValue(3, 19, index)
cfg.Time = TableGetValue(3, 20, index)
cfg.OnworkFxType = TableGetValue(3, 21, index)
cfg.OnworkFxId = TableGetValue(3, 22, index)
cfg.DoneFxType = TableGetValue(3, 23, index)
cfg.DoneFxId = TableGetValue(3, 24, index)
cfg.StandbyAction = TableGetValue(7, 0, index)
cfg.OnworkAction = TableGetValue(7, 1, index)
cfg.SpeedUpCost = TableGetValue(3, 25, index)
cfg.SpeedUpCostNew = TableGetValue(6, 0, index)
cfg.FuelItemId = TableGetValue(11, 0, index)
cfg.FuelAddTime = TableGetValue(11, 1, index)
cfg.IsFreeFirstTime = TableGetValue(3, 26, index)
return cfg
end
dict.count = 31
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- GameConfig
local function InitConfig()
local dict = {}
LTConfig.GameConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('GameConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('GameConfig')
return cfg
end
dict.count = 0
-- ID常量
-- KeyValue 常量
dict.HurtShaderBlendColor_R = 255
dict.HurtShaderBlendColor_G = 255
dict.HurtShaderBlendColor_B = 255
dict.HurtShaderBlendColor_A = 100
dict.HurtShaderBlendColor_Shininess = 3
dict.HurtShaderRimPower = 0.3
dict.HurtShaderLastTime = 0.25
dict.HurtShaderSpaceTime = 0.1
dict.IdleHurtActionTime = 0.5
dict.RecoverLootHpFactor = 1
dict.CameraEffectFlySpeed = 20
dict.RangeLockRate = 1.2
dict.LockNextEnemyDistance = 5
dict.AutoGetAimAngle = 20
dict.AutoGetAimRadius = 0.5
dict.ParkourCoinPerfect = 10
dict.ParkourCoinExcellent = 5
dict.ParkourCoinGreat = 2
dict.QTECoinPerfect = 30
dict.QTECoinExcellent = 20
dict.QTECoinGreat = 10
dict.CoinNumLower = 8
dict.CoinNumUpper = 12
dict.ShootDelayRunTime = 0.5
dict.MaxGold = 100000000
dict.VitalityRecoverTime = 360
dict.TouchCastTime = 0.1
dict.RaidMoneyEnemyRate = 0.8
dict.RaidMoneyEnemyPer = 0.3
dict.RaidExpEnemyRate = 0.3
dict.NoSlotFixLevel = 5
dict.BossLootWeight = 10
dict.EnemyIndicatorMaxDistance = 35
dict.EnemyIndicatorPosition = 550
dict.EliteEnemyIndicatorPosition = 500
dict.CloseRaidEndPanelTime = 30
dict.HurtActionSpaceTime = 0.03
dict.HurtBlurSpaceTime = 0
dict.EquipmentQualityThreshold = 29
dict.ArenaTimes = 10
dict.LogInCharacterRotateSpeed = 6
dict.PlayerNameMaxLength = 7
dict.PlayerNameMinLength = 2
dict.OpenRaidPressTime = 2
dict.RandomExpressionDelay = 10
dict.RandomActionDelay = 10
dict.GuideArrowSpeed = 7
dict.MeleeLockRange = 4
dict.OpenRaidUnpressTime = 6
dict.MeleeResist = 1
dict.ShootResist = 1
dict.DailyQuest1 = 60000118
dict.DailyQuest2 = 60000119
dict.DailyQuest3 = 60000120
dict.DailyQuest4 = 60000121
dict.PvpDamageReduceRatio = 0.2
dict.DailyQuest5 = 60000122
dict.DailyQuest6 = 60000123
dict.DailyQuest7 = 60000124
dict.DailyQuest8 = 60000125
dict.DailyQuest9 = 60000127
dict.DailyQuest10 = 60000128
dict.WheelMinSpeed = 60
dict.WheelMaxSpeed = 180
dict.ImmuneHurtFontCd = 0.8
dict.EnemyDeathFocusIn = 0.1
dict.EnemyDeathFocusStay = 0.4
dict.EnemyDeathFocusOut = 0.2
dict.BulletCheckHitMaxSpeed = 50
dict.DeathGrayColor_R = 0.4
dict.DeathGrayColor_G = 0.4
dict.DeathGrayColor_B = 0.4
dict.DeathGrayColor_A = 0.8
dict.MaxKillInterval = 60
dict.WheelMinAngle = 10
dict.ExtraAimGrade = 1
dict.GeneralHealBasic = 0.2
dict.GeneralHealRate = 0.000333
dict.DialogCoverColor = 0.3
dict.RaidSelectRotateSpeed = 2
dict.SelectChapterCameraDistance = 155
dict.SelectChapterCameraVerticalAngle = 30
dict.SelectChapterCameraHorizonalAngle = 45
dict.SelectChapterCameraFOV = 30
dict.SelectChapterCameraXOffset = 10
dict.SelectChapterCameraZOffset = 10
dict.RaidSelectRotateDecelerationTime = 0.3
dict.ChapterZoomInMaxTime = 0.6
dict.ChapterZoomInMinTime = 0.3
dict.ChapterZoomInSpeed = 0.004
dict.CoinFlySpeed = 6
dict.RaidSwitchWeaponGuide = 23150036
dict.BattleWinKill = 10
dict.BattleWinScore = 600
dict.BattleWinScoreGap = 250
dict.BattleOvertimeMax = 90
dict.BattlePlayerCount = 6
dict.BattleStandardPlayerCount = 6
dict.BattleJobCountMax = 2
dict.BattleLastTime = 320
dict.BattleRespawnTime = 20
dict.BattleStartCountdown = 20
dict.BattleCountdownLength = 10
dict.BattleKillPoint = 5
dict.BattleDeathPoint = 0
dict.BattleCoKillPoint = 1
dict.BattleAssistPoint = 1
dict.BattleAssistJudgeTime = 10
dict.BattleWinLosePanelTime = 3
dict.BattleGroupEvalPanelTime = 15
dict.BattlePersonalEvalPanelTime = 15
dict.BattleGroupEvalBlurDepth = 13
dict.BattleEvalShowSelfProbability = 0.5
dict.ObjectRadius = 9.5
dict.OccupyRateUpdatePeriod = 0.5
dict.OccupyRateChangeValue = 0.1
dict.ObjectOccupyPoint = 20
dict.ObjectHoldPeriod = 20
dict.ObjectHoldPoint = 8
dict.ObjectLockTime = 25
dict.BattleFlagPoint = 15
dict.OneOnOneRebirthTime = 8
dict.OneOnOneResetCost = 10
dict.OneOnOneResetEnergy = 0.5
dict.BattleRewardTimePerDay = 5
dict.PvpInitialScore = 300
dict.PvpMinScore = 800
dict.BattleMvpMark = 40
dict.BattleBestLoseMark = 20
dict.BattleWinMark = 200
dict.BattleLoseMark = 150
dict.MaxPvpMark = 999999
dict.BattleBasicScore = 52
dict.BattleBasicLoseScore = 50
dict.BattleQuitPunishScore = 30
dict.BattleKillRankRate = 80
dict.BattleAssistRankRate = 40
dict.BattleDamageRankRate = 1
dict.BattleHealRankRate = 1.5
dict.BattleFirstMatchCountDown = 300
dict.BattleMatchCountDown = 60
dict.CloseRaidSound = 53300109
dict.LoginInterface = 53300111
dict.EnemyEffectVisiableCount = 4
dict.PlayerResumeNavTime = 0.5
dict.LootOnFloorMaxTime = 0.6
dict.LootOnFloorMinTime = 0.2
dict.RaidMechGuide = 23150011
dict.TeamMemberLimit = 6
dict.TeamApplyTimeOut = 120
dict.TeamInviteTimeInterval = 30
dict.TeamLeaveTimeout = 600
dict.TeamInviteProcTimeLimit = 60
dict.InvestRefreshCost = 10
dict.InvestCount = 5
dict.FearFactorWaitTime = 15
dict.TeamMatchTimeDuration = 600
dict.ProtectPrepareTime = 3
dict.ProtectEnemyRandomX = 5
dict.ProtectEnemyRandomZ = 5
dict.FortressSwitchTime = 9999
dict.FortressSwitchFrequency = 1
dict.EquipmentSlot1Number = 20
dict.EquipmentSlot2Number = 20
dict.EquipmentSlot3Number = 20
dict.TeamFollowStartDis = 1.5
dict.TeamFollowEndDis = 1
dict.TeamFollowLoseTargetDis = 10
dict.EnterMemPortalWait = 2.7
dict.TeamRaidDifficultHp = 3
dict.TeamRaidDifficultShootPower = 3
dict.TeamRaidDifficultAtk = 1.3
dict.TeamRaidDifficultHp1 = 3.5
dict.TeamRaidDifficultShootPower1 = 3.5
dict.TeamRaidDifficultAtk1 = 1.4
dict.TeamRaidDifficultHp2 = 4.6
dict.TeamRaidDifficultShootPower2 = 4.6
dict.TeamRaidDifficultAtk2 = 1.5
dict.ProtectRaidBossID = 40100059
dict.ProtectRaidFortID = 40100048
dict.ProtectRaidInitHp = 0.2
dict.DefaultSkillVolume = 15
dict.ProtectRaidRageValueInc = 0.3
dict.ProtectSpawnEnemyMaxDelay = 3
dict.AwesomeSkillKillMonster = 2
dict.AwesomeSkillDamageBoss = 0.5
dict.RankMinValuelv = 10
dict.RankMinValueFightCapacity = 1500
dict.RankMinPVPScore = 500
dict.RankingPublishPeriod = 600
dict.DialogHorizontalDis = 0.1
dict.DialogVerticalDis = 0.1
dict.DialogHorizontalZoom = 0.1
dict.DialogVerticalZoom = 0.1
dict.DialogVibrateTime = 0.2
dict.DialogRoll = 1200
dict.LootNameHeight = 0.8
dict.RangeMax = 25
dict.ShootRMax = 12
dict.BulletNumMax = 500
dict.BreakRateMax = 15
dict.RecoverBulletMax = 50
dict.HPBarShowTime = 2
dict.ShootRotateAngleMax = 120
dict.EquipmentLootRange = 7
dict.ChargeNumber = 3
dict.CostPerSecond = 0.3
dict.CostMovingFactor = 1
dict.InitCostValue = 5
dict.IsDeadCostRegen = true
dict.MaxCostValue = 10
dict.HuzhongwuAskTime = 5
dict.HuzhongwuAnswerTime = 15
dict.HuzhongwuWaitTime = 5
dict.HuzhongwuEndTime = 5
dict.HuzhongwuMonsterMax = 14
dict.HuzhongwuMonsterMin = 7
dict.SSchangeState = 5
dict.CaptainApplicationCd = 60
dict.PressTime = 1
dict.HideMessageAfter = 3
dict.OfflineTime = 900
dict.MercenaryLifeTime = 43200
dict.Midcardidmin = 15900000
dict.Midcardidmax = 15999999
dict.MinCostXuanYuanShou = 2
dict.CardBlockCost = 5
dict.DeathCostValue = 5
dict.SimpleChatEffectThreshold = 3
dict.YiShiAttChangeCD = 0.5
dict.ReHangUpTime = 2.5
dict.MinionDefaultSkill = 51075901
dict.SheshouZhongnu = 51800005
dict.MinionDefaultSkillNew = 51075101
dict.MinionFullScreenSwitch = true
dict.WorldChannelMinLevel = 10
dict.WorldChannelCD = 30
dict.PresentChannelCD = 3
dict.ClickCastRange = 5
dict.DullTimePrintUpPixel = 250
dict.EnchantCost = 1
dict.ModelHidingNumber = 50
dict.ModelHidingThreshold1 = 2
dict.ModelHidingThreshold2 = 4
dict.ModelHidingThreshold3 = 6
dict.ModelHidingCheckInterval = 2
dict.WalkTimeDistanceCoeffa = 0.64
dict.WalkTimeDistanceCoeffb = -45.2
dict.WalkTimeDistanceCoeffc = 1565
dict.RunTimeDistanceCoeffa = -0.0002
dict.RunTimeDistanceCoeffb = 0.15
dict.RunTimeDistanceCoeffc = 0.4
dict.EnergyDistanceCoeffa = 0.0016
dict.EnergyDistanceCoeffb = 0.36
dict.EnergyDistanceCoeffc = 0
dict.EnergyMax = 100
dict.EnergyRestore = 300
dict.EnergyRestorePoint = 1
dict.HungryDamageSkill = 51940006
dict.HungryDamageValue = 200
dict.HungryDamageDenominator = 10000
dict.GridLength = 2
dict.HomeLength = 36
dict.RegisterFreeGold = 25
dict.AllowBuildColor = {1,137,4,255}
dict.ForbibBuildColor = {207,8,20,180}
dict.DailyLoginFreeGold = 0
dict.MaxCorpse = 2
dict.NewSupply = 23000111
dict.NewSupplyMax = 100
dict.NewSupplyMin = 50
dict.ResetBlueprintCost = 25
dict.CutGrassWeapon = 10020003
dict.IdleVoiceMinTime = 45
dict.IdleVoiceMaxTime = 120
dict.WorldGridLength = 15
dict.BuildingList = {10030016,10030017,10030018,10030019,10030088,10030031,10030022,10030023,10030024,10030025,10030064,10030068,10030069,10030070,10030071,10030082,10030081,10030084,10030083}
dict.OutSideRequirement = {10030016,10030022,10030082}
dict.DailyLoginItem = 10800122
dict.FirstDieItemList = '10020007,80;10020008,80;10020018,50;'
dict.BornPoint = '3.40,9.20'
dict.Push24Hours = {12600001,12600002,12600003,12600004,12600005}
dict.Language = '11,16,10,17,12,13,14,15'
dict.Languagelist = 'English,繁體中文,简体中文,日本語,Español,ไทย,Türkçe,한국'
dict.GuideHandTips = '11400075;11400040;11400074;11400047;'
dict.LoadingTips = '1000719;1000720;1000227;1000228;1000215;1000733;1001177;1001178;1001224;1001295;1001435;'
dict.NeighborsRaid = {23000121,23000122}
dict.StandardWeight = 99
dict.TutorialSwitch = false
dict.PetIdMinusUserId = 4095
dict.PetFollowDis = 2
dict.PetUnlockCond = '10700009:10400024'
dict.PVPLockTime = 240
dict.BarsMax = 72
dict.BuildingCamera = 99000014
dict.DirtyDataTime = 30
dict.DirtyValue = 1
dict.DailyLoginItem_1_0_24 = 10800050
dict.FixBuildColor = {189,81,9,255}
dict.SeverMaintennance = '300;180;120;60;30'
dict.ChangeNameDiamond = 200
dict.AnnounceContent = '1001214;'
dict.SevenDaysLoginList = {13900001,13900002,13900003,13900004,13900005,13900006,13900007}
dict.ShareRewardGold = 50
dict.ShareRewardRefreshTime = -1
dict.AnnounceUpdateTitle = '1001055'
dict.WorldGuideRaidId = 23000104
dict.RandomRaidMaxNum = 3
dict.RandomRaidProbFactor = 1
dict.MaxMotorFuel = 200
dict.FuelMountConsumeTime = 30
dict.FuelMountConsumeValue = 0
dict.FuelDistanceCoeffa = 0.0058
dict.FuelDistanceCoeffb = 0.45
dict.FuelDistanceCoeffc = 3.1
dict.FuelTimeDistanceCoeffa = -0.00012
dict.FuelTimeDistanceCoeffb = 0.08
dict.FuelTimeDistanceCoeffc = 0.2
dict.MotorcycleParkingPoint = '-20.1,0,0.08'
dict.ChatOpen = true
dict.FuelItemGroup = {10010031}
dict.LanguageReview = '10'
dict.LanguagelistReview = '简体中文'
dict.MotorInitialFuel = 80
dict.TimeLimitGiftQueue = {12510065,12510066,12510067,12510068,12510069,12510070,12510076,12510077,12510087}
dict.DoubleDiamondVersion = 2
dict.DiamondsIcon = '300,Icon_Diamonds1;1000,Icon_Diamonds2;2000,Icon_Diamonds3;4000,Icon_Diamonds4;12000,Icon_Diamonds5;30000,Icon_Diamonds6;'
dict.PetBtnUnlockLevel = 6
dict.WildPetTime = 60
dict.PetTaskCallBackMax = 6
dict.PetTaskCallBackPriceLadder = {0.5,1,1.5,2,2.5,3}
dict.PetTraitName = {1001557,1001558,1001559,1001560,1001561}
dict.PetTraitDesc = {1001562,1001563,1001564,1001565,1001566}
dict.UnlockChatFurniture = 10030014
dict.NewbieKilledRewardTimes = 1
dict.NewbieKilledRewardList = '10020007,80;10020008,80;10020018,70;'
dict.NewbieKilledRewardLang1 = '1000416'
dict.NewbieKilledRewardLang2 = '1000417'
dict.NewbieKilledRewardIcon = 'Shop_Bg_KilledReward'
dict.NewStarvedRewardTimes = 1
dict.NewbieStarvedRewardList = '10010004,5;10010003,5;'
dict.NewbieStarvedRewardLang1 = '1001787'
dict.NewbieStarvedRewardLang2 = '1001788'
dict.NewbieStarvedRewardIcon = 'Shop_Bg_StarvedReward'
dict.AutoUnlockLevel = 8
dict.BagCookGotoId = 11000109
dict.BagCookUnlockLevel = 6
dict.BagDrawingUnlockLevel = 6
dict.ToolsJumpId = {10020001,10020002,10020011}
dict.SneakGuide = 12700021
dict.ManualTips = '1000215,1000213;1000211,1000212;1000222,1000223,1001866;1000227,1000225;1000226,1001863,1001864;1000230,1000218,1000231;1002481,1002482,1002483;1002484,1002485;'
dict.ManualFreeEnergyTimes = 1
dict.ManualFreeEnergyNum = 80
dict.ManualCountdown = 1
dict.ZombieComingStart = {-141.5,15,-6.9}
dict.ZombieComingEnd = {-10,0,2.25}
dict.HaystackFireTips = '11407078;11407079;11407080;11407081;11407082;11407083;11407084;11407085;11407086;'
dict.WorldMapScaleMax = 45
dict.WorldMapScaleMin = 25
dict.WorldMapScaleDefault = 30
dict.WorldMapScaleSens = 2
dict.GuideArrowHeight = 0.08
dict.PickBodyTime = 1200
dict.PickBodyHint = 5
dict.PickBodyIsOn = 1
dict.ClanApplyTimeLimit = 86400
dict.ClanApplyListLimit = 10000
dict.ClanPlayerNumLimit = 30
dict.ClanUnlockCondition = 10030049
dict.ClanCreateCostType = 1
dict.ClanCreateDiamond = 50
dict.ClanCreateItem = '10000006,100'
dict.ClanDayGift = '10010031,2;10000093,1;'
dict.ClanRaidId = 23000140
dict.ClanRefreshTime = '1899/12/30 20:00'
dict.ClanNameLimit = 20
dict.PlayerClanApplyLimit = 10
dict.ClanBossDropShow = '10020050,1;10020058,1;10020059,1;10020062,1;10020057,1;10020052,1;10020049,1;10020056,1;10020054,1;10020041,1;10020026,1;10010033,1;10010034,1;10000085,3;10000086,3;10000070,3;10010031,5;'
dict.ServerPlayerLimit = 5000
dict.ScenePlayerLimit = 2000
dict.ScenePlayerBlock = 1000
dict.ServerLoad = 5000
dict.ServerLoadRedundance = 1000
dict.ClientMaxIntervalTime = 0.05
dict.ClientPreMoveInterval = 0.5
dict.ServerPushInterval = 0.15
dict.PlayerAutoLevelUpLevel = 300
dict.PlayerExpGainRate = 1
dict.MaxMoney = 100000000
dict.FriendLimit = 100
dict.MaxDeleteMailNum = 6
dict.MaxOpenMailNum = 6
dict.MaxMailAttachItemNum = 6
dict.MaxMailTitleLength = 22
dict.MaxMailContentLength = 280
dict.MailSendPrice = 10
dict.MailMaxNumber = 50
dict.MailStayTime = 30
dict.MailLastReceiversRecordNum = 5
dict.MailDayNum = 50
dict.PieceRefreshScoreWeight = 2.75
dict.IdentifyScoreWeight = 2.29
dict.MinDistanceRatioPerMove = 0.6
dict.CameraFocusExpFactor = 5
dict.InitialEnergy = 100
dict.EnergyPerFiveMinutes = 1
dict.AudioRadius = 7
dict.ServerDomain = 'z2.zgirls.net'
dict.Chatbubble = true
dict.DiscardRandomRage = 2
dict.CollectItemEffectLogAngularDistance = -0.2
dict.BodyHitForceTimes = 1
dict.NormalDeadHitForceXMax = 2
dict.NormalDeadHitForceXMin = 1.5
dict.NormalDeadHitForceYMax = 0.5
dict.NormalDeadHitForceYMin = 0.2
dict.PlayTurnActionForAngle = 30
dict.RandomMoveBaseDistance = 2
dict.JumpStartXZSpeed = 4
dict.Deathbody_Visiable_Count = 3
dict.DefaultFov = 40
dict.DefaultCameraFarClip = 100
dict.DropItemEffectHeight = 2
dict.DropItemEffectSpeed = 3
dict.CollectItemEffectSpeed = 6
dict.CloseRagdollTime = 4
dict.ShootSpeedSwithDelay = 0.2
dict.RecoverBulletTime = 0.5
dict.ShootPowerCritRatio = 2
dict.RandomMoveDistance = 1
dict.JumpStartSpeed = 7.5
dict.BattleQuitDelay = 1
dict.XRay_ShaerColor_R = 117
dict.XRay_ShaerColor_G = 128
dict.DefaultCameraDistance = 16
dict.DefaultCameraVAngle = 38
dict.DropItemProtectTime = 10
dict.MaxPickLootDistance = 6
dict.DeadHitUpForceMax = 0.32
dict.FireLimit = 20
dict.DistanceRatio = 0.066
dict.WeakRevivePrice = 1000
dict.TreatFactor = 0.5
dict.JumpAccSpeed = -21
dict.DropHealthPotionEffectSpeed = 5
dict.ChangeTargetCD = 0
dict.BodySinkSpeed = -0.6
dict.XRay_ShaerColor_B = 255
dict.XRay_ShaerColor_A = 82
dict.DropItemRotation = 1
dict.DropItemDefaultTime = 0.6
dict.CollectItemEffectHeight = 2.5
dict.DeadHitUpForceMin = 0.3
dict.CritBaseDamage = 2
dict.WeakReviveRecover = 0.25
dict.RaidReviveRecover = 0.1
dict.TreatThreatFactor = 1
dict.TreatGunFactor = 0.8
dict.JumpStartXZSpeedRate = 0.5
dict.DropHealthPotionDefaultTime = 0.3
dict.DropItemDelayTime = 0.6
dict.WaiteTimeAfterLocked = 0.1
dict.OffBattleTime = 5
dict.SelectRange = 8
dict.AutoAttackRange = 6
dict.MoveAttackRange = 6
dict.ScreenSwitchTime = 0.5
dict.ScreenZoom = 0.1
dict.SearchGapTime = 2
dict.BuildingMass = 100000
dict.BossDieHpBarStayTime = 2.5
dict.PackageReorderInterval = 5
dict.ItemLinkValidTime = 86400
dict.MiniMapBlur = {0.95,0.95}
-- 枚举常量
end
InitConfig()
-- GatherConfig
local function InitConfig()
local dict = {}
LTConfig.GatherConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('GatherConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('GatherConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.Desc = TableGetValue(7, 1, index)
cfg.Type = TableGetValue(3, 1, index)
cfg.Group = TableGetValue(3, 2, index)
cfg.ObjMod = TableGetValue(7, 2, index)
cfg.ObjIcon = TableGetValue(7, 3, index)
cfg.GatherIcon = TableGetValue(7, 4, index)
cfg.ObjRange = TableGetValue(6, 0, index)
cfg.OpCircleDiameter = TableGetValue(6, 1, index)
cfg.GatherRange = TableGetValue(6, 2, index)
cfg.OpCond = TableGetValue(7, 5, index)
cfg.ObjAct = TableGetValue(7, 6, index)
cfg.PlayerAct = TableGetValue(3, 3, index)
cfg.GatherTime = TableGetValue(6, 3, index)
cfg.GatherAudio = TableGetValue(7, 7, index)
cfg.CDIcon = TableGetValue(7, 8, index)
cfg.PVPFreezeTime = TableGetValue(6, 4, index)
cfg.DisappearTime = TableGetValue(6, 5, index)
cfg.DisappearEmpty = TableGetValue(1, 0, index)
cfg.GatherHp = TableGetValue(2, 0, index)
cfg.GatherCond = TableGetValue(7, 9, index)
cfg.GatherConsume = TableGetValue(7, 10, index)
cfg.TriggerType = TableGetValue(3, 4, index)
cfg.TriggerId = TableGetValue(3, 5, index)
cfg.SceneRoomTrigger = TableGetValue(3, 6, index)
cfg.LootId = TableGetValue(2, 1, index)
cfg.GatherDrop = TableGetValue(7, 11, index)
cfg.Obstruct = TableGetValue(3, 7, index)
cfg.Exp = TableGetValue(3, 8, index)
cfg.IsAutoPick = TableGetValue(1, 1, index)
cfg.IsGatherBar = TableGetValue(1, 2, index)
cfg.Effect = TableGetValue(7, 12, index)
cfg.Weight = TableGetValue(3, 9, index)
cfg.Weight_1_0_51 = TableGetValue(3, 10, index)
cfg.GatheredState = TableGetValue(3, 11, index)
cfg.GatherEffect = TableGetValue(3, 12, index)
cfg.CollisionType = TableGetValue(2, 2, index)
cfg.CollisionRadius = TableGetValue(6, 6, index)
cfg.OffsetX = TableGetValue(6, 7, index)
cfg.OffsetZ = TableGetValue(6, 8, index)
cfg.CollisionX = TableGetValue(6, 9, index)
cfg.CollisionZ = TableGetValue(6, 10, index)
cfg.DisLeft = TableGetValue(6, 11, index)
cfg.DisRight = TableGetValue(6, 12, index)
cfg.GatheredAction = TableGetValue(7, 13, index)
cfg.GatheredDisappear = TableGetValue(7, 14, index)
cfg.GatheredObjMod = TableGetValue(7, 15, index)
cfg.MiniMapIcon = TableGetValue(7, 16, index)
cfg.DeleteCond = TableGetValue(2, 3, index)
cfg.GatherIdlebattle = TableGetValue(3, 13, index)
return cfg
end
dict.count = 374
-- ID常量
dict.Corpse = 10900033
dict.MonsterCorpse = 10900035
dict.Empty = 10900143
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- GatherNpcConfig
local function InitConfig()
local dict = {}
LTConfig.GatherNpcConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('GatherNpcConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('GatherNpcConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.NickName = TableGetValue(7, 1, index)
cfg.ModelId = TableGetValue(3, 1, index)
cfg.CanChoose = TableGetValue(1, 0, index)
cfg.Type = TableGetValue(3, 2, index)
cfg.NameDiaplay = TableGetValue(3, 3, index)
cfg.EffectRadius = TableGetValue(6, 0, index)
cfg.Visible = TableGetValue(1, 1, index)
cfg.OnGround = TableGetValue(1, 2, index)
cfg.ButtonType = TableGetValue(3, 4, index)
cfg.ActionGroupId = TableGetValue(3, 5, index)
cfg.FunAction = TableGetValue(3, 6, index)
cfg.SingOverAction = TableGetValue(3, 7, index)
cfg.DieAfterPick = TableGetValue(1, 3, index)
cfg.RebirthTime = TableGetValue(6, 1, index)
cfg.VanishTime = TableGetValue(6, 2, index)
cfg.DissolveType = TableGetValue(3, 8, index)
cfg.SingTime = TableGetValue(6, 3, index)
cfg.SingLabel = TableGetValue(7, 2, index)
cfg.SingAnnoucement = TableGetValue(3, 9, index)
cfg.GatherItem = TableGetValue(11, 0, index)
cfg.GatherItemNumber = TableGetValue(11, 1, index)
cfg.GatherItemProbability = TableGetValue(14, 0, index)
cfg.LootSlotId1 = TableGetValue(3, 10, index)
cfg.Probability1 = TableGetValue(6, 4, index)
cfg.LootSlotId2 = TableGetValue(3, 11, index)
cfg.Probability2 = TableGetValue(6, 5, index)
cfg.LootSlotId3 = TableGetValue(3, 12, index)
cfg.Probability3 = TableGetValue(6, 6, index)
cfg.IsClient = TableGetValue(1, 4, index)
cfg.ActiveVehicleId = TableGetValue(3, 13, index)
cfg.PickAddBuffId = TableGetValue(3, 14, index)
cfg.RequireBuffId = TableGetValue(3, 15, index)
return cfg
end
dict.count = 2
-- ID常量
dict.GuanningFlag = 42000001
dict.GuanningFlagNPC = 42000002
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- GeneralModelConfig
local function InitConfig()
local dict = {}
LTConfig.GeneralModelConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('GeneralModelConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('GeneralModelConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.ItemNames = TableGetValue(15, 0, index)
cfg.Model = TableGetValue(7, 1, index)
cfg.ModelLow = TableGetValue(7, 2, index)
cfg.WeaponModel = TableGetValue(7, 3, index)
cfg.WeaponModelAngle = TableGetValue(8, 0, index)
cfg.BagModel = TableGetValue(7, 4, index)
cfg.BagModelAngle = TableGetValue(8, 1, index)
cfg.Avatar = TableGetValue(3, 1, index)
cfg.DefaultHeadMesh = TableGetValue(7, 5, index)
cfg.DefaultBodyMesh = TableGetValue(7, 6, index)
cfg.DefaultLegMesh = TableGetValue(7, 7, index)
cfg.DefaultFootMesh = TableGetValue(7, 8, index)
cfg.IsFlyModel = TableGetValue(1, 0, index)
cfg.IsBuildingModel = TableGetValue(1, 1, index)
cfg.IsRangedModel = TableGetValue(1, 2, index)
cfg.CollideGroup = TableGetValue(3, 2, index)
cfg.ZoomRate = TableGetValue(6, 0, index)
cfg.BloodPanelSize = TableGetValue(3, 3, index)
cfg.ShadowSize = TableGetValue(6, 1, index)
cfg.Effect = TableGetValue(11, 0, index)
cfg.BloodCritEffect = TableGetValue(11, 1, index)
cfg.BloodNormalEffect = TableGetValue(11, 2, index)
cfg.ShowBlood = TableGetValue(6, 2, index)
cfg.EffectCoordinate = TableGetValue(8, 2, index)
cfg.ShowBloodInterval = TableGetValue(6, 3, index)
cfg.DamageTextHeightOffset = TableGetValue(6, 4, index)
cfg.OnlyUpBodyRotation = TableGetValue(1, 3, index)
cfg.TwoBodyFace = TableGetValue(1, 4, index)
cfg.TurningSmoothing = TableGetValue(6, 5, index)
cfg.RunSpeed = TableGetValue(6, 6, index)
cfg.ActionGroup = TableGetValue(3, 4, index)
cfg.BattleActionGroup = TableGetValue(3, 5, index)
cfg.ActiveActionGroup = TableGetValue(3, 6, index)
cfg.IdleRandomAction = TableGetValue(11, 3, index)
cfg.RunRandomAction = TableGetValue(11, 4, index)
cfg.ModelChangeForHps = TableGetValue(14, 0, index)
cfg.ModelChangeIds = TableGetValue(11, 5, index)
cfg.ModelChangeEffectIds = TableGetValue(11, 6, index)
cfg.ExplodeChance = TableGetValue(6, 7, index)
cfg.ExplodeEffect = TableGetValue(11, 7, index)
cfg.DeadExplosionForce = TableGetValue(6, 8, index)
cfg.OnDeathActionForPhysics = TableGetValue(1, 5, index)
cfg.TimeBeforePhysical = TableGetValue(6, 9, index)
cfg.DeadAction = TableGetValue(3, 7, index)
cfg.DeadModels = TableGetValue(11, 8, index)
cfg.VanishTime = TableGetValue(6, 10, index)
cfg.RemoveDelay = TableGetValue(6, 11, index)
cfg.DissolveType = TableGetValue(3, 8, index)
cfg.DeathEffectDelay = TableGetValue(14, 1, index)
cfg.DeathEffect = TableGetValue(11, 9, index)
cfg.DeathScreenEffect = TableGetValue(3, 9, index)
cfg.IntoFightEffect = TableGetValue(11, 10, index)
cfg.LeaveFightEffect = TableGetValue(11, 11, index)
cfg.BodySize = TableGetValue(3, 10, index)
cfg.MassRate = TableGetValue(6, 12, index)
cfg.MaterialType = TableGetValue(3, 11, index)
cfg.IgnoreCollider = TableGetValue(1, 6, index)
cfg.BodyHeight = TableGetValue(6, 13, index)
cfg.BodyRadius = TableGetValue(6, 14, index)
cfg.IsEmptyAction = TableGetValue(1, 7, index)
cfg.HasTurnAction = TableGetValue(1, 8, index)
cfg.NoShowFlash = TableGetValue(1, 9, index)
cfg.FlashRimPower = TableGetValue(6, 15, index)
cfg.IsHurtBlur = TableGetValue(1, 10, index)
cfg.UseEffectShader = TableGetValue(1, 11, index)
cfg.FootSound = TableGetValue(3, 12, index)
cfg.IdleSound = TableGetValue(3, 13, index)
cfg.InteractiveColliderScale = TableGetValue(6, 16, index)
cfg.HasCommonHurtAction = TableGetValue(1, 12, index)
cfg.NameboardHeight = TableGetValue(6, 17, index)
cfg.SceneSoundEffect = TableGetValue(11, 12, index)
cfg.SceneSoundEffectParm = TableGetValue(3, 14, index)
cfg.ShowerUpdateNames = TableGetValue(15, 1, index)
return cfg
end
dict.count = 197
-- ID常量
dict.Me = 86000104
dict.EmptyModel = 86000322
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- GovernNpcConfig
local function InitConfig()
local dict = {}
LTConfig.GovernNpcConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('GovernNpcConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('GovernNpcConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.QuestId = TableGetValue(3, 1, index)
cfg.OnAccept = TableGetValue(7, 0, index)
cfg.OnFinish = TableGetValue(7, 1, index)
cfg.OnSubmit = TableGetValue(7, 2, index)
return cfg
end
dict.count = 0
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- GrowthConfig
local function InitConfig()
local dict = {}
LTConfig.GrowthConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('GrowthConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('GrowthConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Lv = TableGetValue(3, 1, index)
cfg.Exp = TableGetValue(5, 0, index)
return cfg
end
dict.count = 150
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- GuideConfig
local function InitConfig()
local dict = {}
LTConfig.GuideConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('GuideConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('GuideConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Rank = TableGetValue(3, 1, index)
cfg.Title = TableGetValue(7, 0, index)
cfg.Type = TableGetValue(3, 2, index)
cfg.CompCond = TableGetValue(7, 1, index)
cfg.DialogActionId = TableGetValue(3, 3, index)
cfg.NextId = TableGetValue(3, 4, index)
cfg.CompHint = TableGetValue(7, 2, index)
cfg.Desc = TableGetValue(7, 3, index)
cfg.QuestEvent = TableGetValue(7, 4, index)
cfg.AIEvent = TableGetValue(7, 5, index)
cfg.ActionZone = TableGetValue(14, 0, index)
cfg.Rewards = TableGetValue(7, 6, index)
cfg.Instruct = TableGetValue(3, 5, index)
cfg.InstructParameter = TableGetValue(7, 7, index)
cfg.TriggerRaidId = TableGetValue(3, 6, index)
cfg.GuideArrowType = TableGetValue(3, 7, index)
cfg.GuideArrowPara = TableGetValue(3, 8, index)
return cfg
end
dict.count = 89
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- HouseConfig
local function InitConfig()
local dict = {}
LTConfig.HouseConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('HouseConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('HouseConfig')
return cfg
end
dict.count = 0
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- HurtEffectConfig
local function InitConfig()
local dict = {}
LTConfig.HurtEffectConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('HurtEffectConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('HurtEffectConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Desc = TableGetValue(7, 0, index)
cfg.EffectId = TableGetValue(11, 0, index)
cfg.NoHurtFlash = TableGetValue(1, 0, index)
cfg.TargetType = TableGetValue(3, 1, index)
cfg.HittingPower = TableGetValue(3, 2, index)
cfg.BreakRate = TableGetValue(6, 0, index)
cfg.PowerRate = TableGetValue(3, 3, index)
cfg.StiffId = TableGetValue(3, 4, index)
cfg.StiffRate = TableGetValue(6, 1, index)
cfg.StiffDirType = TableGetValue(3, 5, index)
cfg.MoveDelay = TableGetValue(6, 2, index)
cfg.MoveTime = TableGetValue(6, 3, index)
cfg.MoveX = TableGetValue(6, 4, index)
cfg.MoveY = TableGetValue(6, 5, index)
cfg.HurtActionTime = TableGetValue(6, 6, index)
cfg.IsPull = TableGetValue(1, 1, index)
cfg.PullTime = TableGetValue(6, 7, index)
cfg.PullRandRadius = TableGetValue(6, 8, index)
cfg.PullXMove = TableGetValue(6, 9, index)
cfg.PullXMin = TableGetValue(6, 10, index)
cfg.PullYMove = TableGetValue(6, 11, index)
cfg.SelfActionDTime = TableGetValue(6, 12, index)
cfg.TargetActionDTime = TableGetValue(6, 13, index)
cfg.TargetActionDSpeed = TableGetValue(6, 14, index)
cfg.NoDeadFlyTime = TableGetValue(6, 15, index)
cfg.DeadForceX = TableGetValue(14, 0, index)
cfg.DeadForceY = TableGetValue(14, 1, index)
cfg.ImprisonType = TableGetValue(3, 6, index)
cfg.ImprisonBindBone = TableGetValue(7, 1, index)
return cfg
end
dict.count = 151
-- ID常量
dict.FlameHurt = 55000036
dict.TreeHurt = 55000142
dict.TreeSpecialHurt = 55000159
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- HurtStiffConfig
local function InitConfig()
local dict = {}
LTConfig.HurtStiffConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('HurtStiffConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('HurtStiffConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.ImmumeFlyStiffId = TableGetValue(3, 1, index)
cfg.MoveXMin = TableGetValue(6, 0, index)
cfg.MoveXMax = TableGetValue(6, 1, index)
cfg.ActionList = TableGetValue(11, 0, index)
cfg.ActionTimes = TableGetValue(14, 0, index)
return cfg
end
dict.count = 7
-- ID常量
dict.Stand = 1
dict.KnockMove = 2
dict.KnockDown = 3
dict.Fly = 4
dict.Pause = 5
dict.PauseAndKnockMove = 6
dict.Fall = 7
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ImageConfig
local function InitConfig()
local dict = {}
LTConfig.ImageConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ImageConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ImageConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.ImgName = TableGetValue(7, 0, index)
cfg.AtlasName = TableGetValue(7, 1, index)
cfg.Path = TableGetValue(7, 2, index)
return cfg
end
dict.count = 349
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- InteractFurnitureParaConfig
local function InitConfig()
local dict = {}
LTConfig.InteractFurnitureParaConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('InteractFurnitureParaConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('InteractFurnitureParaConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.ActionId = TableGetValue(3, 1, index)
cfg.FxId = TableGetValue(7, 0, index)
cfg.Consume = TableGetValue(7, 1, index)
cfg.Time = TableGetValue(6, 0, index)
cfg.ProductType = TableGetValue(7, 2, index)
cfg.Product = TableGetValue(7, 3, index)
cfg.ModelOffset = TableGetValue(8, 0, index)
cfg.RewardCoolDown = TableGetValue(3, 2, index)
cfg.StateType = TableGetValue(11, 0, index)
cfg.StateValue = TableGetValue(10, 0, index)
cfg.ConsumeTitle = TableGetValue(7, 4, index)
cfg.ConsumeDesc = TableGetValue(7, 5, index)
cfg.EffectDesc = TableGetValue(7, 6, index)
return cfg
end
dict.count = 3
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ItemConfig
local function InitConfig()
local dict = {}
LTConfig.ItemConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ItemConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ItemConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Categry = TableGetValue(3, 1, index)
cfg.Type = TableGetValue(3, 2, index)
cfg.SubType = TableGetValue(3, 3, index)
cfg.CDIcon = TableGetValue(7, 0, index)
cfg.Name = TableGetValue(7, 1, index)
cfg.Desc = TableGetValue(7, 2, index)
cfg.ItemFrom = TableGetValue(7, 3, index)
cfg.Icon = TableGetValue(7, 4, index)
cfg.ModelName = TableGetValue(7, 5, index)
cfg.ModelMaterial = TableGetValue(7, 6, index)
cfg.Order = TableGetValue(3, 4, index)
cfg.StackNum = TableGetValue(2, 0, index)
cfg.Weight = TableGetValue(3, 5, index)
cfg.RelatedId = TableGetValue(3, 6, index)
cfg.UseAudios = TableGetValue(7, 7, index)
cfg.Cost = TableGetValue(3, 7, index)
cfg.OnSaleCost = TableGetValue(3, 8, index)
cfg.AutoUsed = TableGetValue(1, 0, index)
cfg.CanDeleted = TableGetValue(1, 1, index)
cfg.BluePrintId = TableGetValue(3, 9, index)
cfg.LootId = TableGetValue(3, 10, index)
cfg.Durable = TableGetValue(1, 2, index)
cfg.LinkType = TableGetValue(3, 11, index)
cfg.LinkId = TableGetValue(3, 12, index)
cfg.UseScript = TableGetValue(7, 8, index)
cfg.SketchPartName = TableGetValue(7, 9, index)
cfg.Quality = TableGetValue(3, 13, index)
cfg.StackNumber = TableGetValue(3, 14, index)
cfg.Discard = TableGetValue(1, 3, index)
cfg.ItemType = TableGetValue(2, 1, index)
cfg.ItemPicId = TableGetValue(3, 15, index)
cfg.LootTime = TableGetValue(3, 16, index)
cfg.Description = TableGetValue(7, 10, index)
cfg.LootModel = TableGetValue(7, 11, index)
cfg.BuyPrice = TableGetValue(3, 17, index)
cfg.SellPrice = TableGetValue(3, 18, index)
cfg.BuyBindingPrice = TableGetValue(3, 19, index)
cfg.SellBindingPrice = TableGetValue(3, 20, index)
cfg.ReturnCost = TableGetValue(3, 21, index)
cfg.LootType = TableGetValue(3, 22, index)
cfg.BroadcastOnGain = TableGetValue(1, 4, index)
cfg.TypeName = TableGetValue(7, 12, index)
cfg.ExpandNumber = TableGetValue(3, 23, index)
cfg.IdentifyId = TableGetValue(3, 24, index)
cfg.RelatedNpcId = TableGetValue(3, 25, index)
cfg.FallEffect = TableGetValue(3, 26, index)
cfg.StayEffect = TableGetValue(3, 27, index)
cfg.CollectFlyEffect = TableGetValue(3, 28, index)
cfg.CollectHitEffect = TableGetValue(3, 29, index)
return cfg
end
dict.count = 500
-- ID常量
-- KeyValue 常量
-- 枚举常量
dict.ItemTypeType = {}
dict.ItemTypeType.Ling = 1
dict.ItemTypeType.Item = 2
dict.ItemTypeType.Consumable = 3
dict.ItemTypeType.Quest = 4
dict.ItemTypeType.Currency = 5
end
InitConfig()
-- ItemDropMonsterDropConfig
local function InitConfig()
local dict = {}
LTConfig.ItemDropMonsterDropConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ItemDropMonsterDropConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ItemDropMonsterDropConfig')
cfg.Id = TableGetValue(3, 0, index)
return cfg
end
dict.count = 4
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ItemDropDropTypeConfig
local function InitConfig()
local dict = {}
LTConfig.ItemDropDropTypeConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ItemDropDropTypeConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ItemDropDropTypeConfig')
cfg.Id = TableGetValue(3, 0, index)
return cfg
end
dict.count = 4
-- ID常量
dict.Silver = 1
dict.Ling = 2
dict.Task = 3
dict.Potion = 4
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ItemDropLimitiedDropConfig
local function InitConfig()
local dict = {}
LTConfig.ItemDropLimitiedDropConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ItemDropLimitiedDropConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ItemDropLimitiedDropConfig')
cfg.Id = TableGetValue(3, 0, index)
return cfg
end
dict.count = 4
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ItemDropDropSubTypeConfig
local function InitConfig()
local dict = {}
LTConfig.ItemDropDropSubTypeConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ItemDropDropSubTypeConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ItemDropDropSubTypeConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Description = TableGetValue(7, 0, index)
cfg.AutoPick = TableGetValue(1, 0, index)
return cfg
end
dict.count = 8
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ItemDropConfig
local function InitConfig()
local dict = {}
LTConfig.ItemDropConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ItemDropConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ItemDropConfig')
return cfg
end
dict.count = 0
-- ID常量
-- KeyValue 常量
dict.DropNameSize = 32
dict.ColorForQuality1 = 'ffffffff'
dict.ColorForQuality2 = '00ff00ff'
dict.ColorForQuality3 = '0000ffff'
dict.ColorForQuality4 = 'ff0000ff'
dict.ColorForQuality5 = 'ff00ffff'
dict.ColorForQuality6 = 'ffb400ff'
dict.AutoPickTime = 15
dict.ItemDisappearkTime = 300
dict.ToAllItemDisappearkTime = 600
dict.ToAllItemPickDistance = 3
dict.RollTime = 30
dict.HalfwayDropTime = 2
dict.ToAllItemDistance = 3
-- 枚举常量
end
InitConfig()
-- ItemDropColorDistributionConfig
local function InitConfig()
local dict = {}
LTConfig.ItemDropColorDistributionConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ItemDropColorDistributionConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ItemDropColorDistributionConfig')
cfg.Id = TableGetValue(3, 0, index)
return cfg
end
dict.count = 3
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- JobConfig
local function InitConfig()
local dict = {}
LTConfig.JobConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('JobConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('JobConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.JobStateID = TableGetValue(3, 1, index)
cfg.ModelId = TableGetValue(3, 2, index)
cfg.ShortName = TableGetValue(7, 1, index)
cfg.WeaponType = TableGetValue(3, 3, index)
cfg.InitWeapon = TableGetValue(3, 4, index)
cfg.SubWeaponId = TableGetValue(11, 0, index)
cfg.MeleeWeaponId = TableGetValue(3, 5, index)
cfg.HeadImage = TableGetValue(3, 6, index)
cfg.LoginHeadImage = TableGetValue(3, 7, index)
cfg.WeaponIcon = TableGetValue(3, 8, index)
cfg.WeaponIconPressed = TableGetValue(3, 9, index)
cfg.WeaponIconClicked = TableGetValue(3, 10, index)
cfg.WeaponIconNormal = TableGetValue(3, 11, index)
cfg.DialogImage = TableGetValue(3, 12, index)
cfg.Description = TableGetValue(7, 2, index)
cfg.Sex = TableGetValue(3, 13, index)
cfg.JobType = TableGetValue(3, 14, index)
cfg.Equipment = TableGetValue(11, 1, index)
cfg.Weapon = TableGetValue(3, 15, index)
cfg.InitEquipment = TableGetValue(11, 2, index)
cfg.Mount = TableGetValue(3, 16, index)
cfg.RandomNameID = TableGetValue(11, 3, index)
cfg.LoginCamera1 = TableGetValue(3, 17, index)
cfg.LoginCamera2 = TableGetValue(3, 18, index)
cfg.LoginCameraRoot = TableGetValue(7, 3, index)
cfg.LoginStartAction = TableGetValue(3, 19, index)
cfg.LoginDownAction = TableGetValue(3, 20, index)
cfg.LoginIdleAction = TableGetValue(3, 21, index)
cfg.LoginSuccessAction = TableGetValue(3, 22, index)
cfg.NameSuccessAction = TableGetValue(3, 23, index)
cfg.LoginPosition = TableGetValue(7, 4, index)
cfg.AbilityBarValue = TableGetValue(11, 4, index)
cfg.JobNameImage = TableGetValue(3, 24, index)
cfg.EnglishJobName = TableGetValue(7, 5, index)
cfg.PerfectModelId = TableGetValue(3, 25, index)
cfg.TeamImageId = TableGetValue(3, 26, index)
cfg.OffLineImage = TableGetValue(3, 27, index)
cfg.RemoteImage = TableGetValue(3, 28, index)
return cfg
end
dict.count = 6
-- ID常量
dict.JiaShiNan = 11000007
dict.SheShouNan = 11000017
dict.YiShiNv = 11000018
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- JobStateConfig
local function InitConfig()
local dict = {}
LTConfig.JobStateConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('JobStateConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('JobStateConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.LvMax = TableGetValue(3, 1, index)
cfg.LvMax_1_0_25 = TableGetValue(3, 2, index)
cfg.LvMax_1_0_24 = TableGetValue(3, 3, index)
cfg.HpMax = TableGetValue(11, 0, index)
cfg.Attack = TableGetValue(11, 1, index)
cfg.MagicAttack = TableGetValue(11, 2, index)
cfg.Defence = TableGetValue(11, 3, index)
cfg.MagicDefence = TableGetValue(11, 4, index)
cfg.Exp = TableGetValue(11, 5, index)
cfg.Hunger = TableGetValue(11, 6, index)
cfg.Thirst = TableGetValue(11, 7, index)
cfg.Weight = TableGetValue(11, 8, index)
cfg.Weight_1_0_51 = TableGetValue(11, 9, index)
cfg.Weight_1_0_21 = TableGetValue(11, 10, index)
cfg.Weight_1_0_17 = TableGetValue(11, 11, index)
cfg.Weight_1_0_15 = TableGetValue(11, 12, index)
cfg.Points = TableGetValue(11, 13, index)
cfg.BornHp = TableGetValue(3, 4, index)
cfg.BornHunger = TableGetValue(3, 5, index)
cfg.BornThirst = TableGetValue(3, 6, index)
cfg.Mass = TableGetValue(3, 7, index)
cfg.BodyRadiusServer = TableGetValue(6, 0, index)
cfg.MoveSpeed = TableGetValue(6, 1, index)
cfg.SneakSpeedRadius = TableGetValue(6, 2, index)
cfg.IdleAudios = TableGetValue(7, 1, index)
cfg.DeathAudios = TableGetValue(7, 2, index)
cfg.BornEquip1 = TableGetValue(7, 3, index)
cfg.BornEquip2 = TableGetValue(7, 4, index)
cfg.BornEquip3 = TableGetValue(7, 5, index)
cfg.BornEquip4 = TableGetValue(7, 6, index)
cfg.BornEquip5 = TableGetValue(7, 7, index)
cfg.BornEquip6 = TableGetValue(7, 8, index)
cfg.BornEquip7 = TableGetValue(7, 9, index)
cfg.BornItems = TableGetValue(7, 10, index)
cfg.Level = TableGetValue(3, 8, index)
cfg.Hardness = TableGetValue(3, 9, index)
cfg.AP = TableGetValue(6, 3, index)
cfg.HpReg = TableGetValue(6, 4, index)
cfg.Mp = TableGetValue(6, 5, index)
cfg.MpReg = TableGetValue(6, 6, index)
cfg.CritR = TableGetValue(6, 7, index)
cfg.SpeedBattle = TableGetValue(6, 8, index)
cfg.EpType = TableGetValue(3, 10, index)
cfg.Ep = TableGetValue(6, 9, index)
cfg.EpReg = TableGetValue(6, 10, index)
cfg.EpBattleReg = TableGetValue(6, 11, index)
cfg.Dam = TableGetValue(6, 12, index)
cfg.Hp = TableGetValue(6, 13, index)
cfg.PhyDef = TableGetValue(6, 14, index)
cfg.MagDef = TableGetValue(6, 15, index)
cfg.BreakPower = TableGetValue(6, 16, index)
cfg.DefaultSkills = TableGetValue(11, 14, index)
cfg.DefaultPassiveSkills = TableGetValue(11, 15, index)
cfg.DefaultPositiveSkills = TableGetValue(11, 16, index)
cfg.NormalSkill = TableGetValue(11, 17, index)
cfg.AwesSkillId = TableGetValue(3, 11, index)
cfg.DefaultSkillPool = TableGetValue(11, 18, index)
cfg.DefaultCards = TableGetValue(11, 19, index)
cfg.CardPool = TableGetValue(11, 20, index)
cfg.InitFighters = TableGetValue(11, 21, index)
cfg.getLingsForTest = TableGetValue(11, 22, index)
return cfg
end
dict.count = 3
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- LevelExpConfig
local function InitConfig()
local dict = {}
LTConfig.LevelExpConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('LevelExpConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('LevelExpConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.NextLevelExp = TableGetValue(5, 0, index)
cfg.CurrentLimitExp = TableGetValue(5, 1, index)
cfg.StandardExp = TableGetValue(3, 1, index)
cfg.RequiredBioBoost = TableGetValue(3, 2, index)
return cfg
end
dict.count = 300
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- LanguageConfig
local function InitConfig()
local dict = {}
LTConfig.LanguageConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('LanguageConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('LanguageConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Content = TableGetValue(7, 0, index)
return cfg
end
dict.count = 16317
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- LingConfig
local function InitConfig()
local dict = {}
LTConfig.LingConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('LingConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('LingConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.SubType = TableGetValue(3, 1, index)
cfg.Job = TableGetValue(3, 2, index)
cfg.UnlockLevel = TableGetValue(2, 0, index)
cfg.Purple_Fixes = TableGetValue(11, 0, index)
cfg.Gold_Fixes = TableGetValue(11, 1, index)
cfg.Gold_Randoms = TableGetValue(11, 2, index)
cfg.cost = TableGetValue(2, 1, index)
cfg.resID = TableGetValue(7, 1, index)
cfg.Explain = TableGetValue(7, 2, index)
cfg.SimpleExplain = TableGetValue(7, 3, index)
cfg.Invisible = TableGetValue(1, 0, index)
cfg.IsPlayTest = TableGetValue(1, 1, index)
cfg.ObjectType = TableGetValue(2, 2, index)
cfg.cardType = TableGetValue(2, 3, index)
cfg.SkillID = TableGetValue(3, 3, index)
cfg.ChoiceIDs = TableGetValue(11, 3, index)
cfg.EnemyID = TableGetValue(11, 4, index)
cfg.EnemySpawnLocation = TableGetValue(1, 2, index)
cfg.EnemyRotate = TableGetValue(1, 3, index)
cfg.lineupPos = TableGetValue(16, 0, index)
cfg.EnemyAngle = TableGetValue(14, 0, index)
cfg.EnemyOccurId = TableGetValue(11, 5, index)
cfg.EnemyDelayTime = TableGetValue(14, 1, index)
cfg.Hp = TableGetValue(2, 4, index)
cfg.Att = TableGetValue(2, 5, index)
cfg.P_Def = TableGetValue(2, 6, index)
cfg.M_Def = TableGetValue(2, 7, index)
cfg.Accessory = TableGetValue(3, 4, index)
cfg.ModelID = TableGetValue(3, 5, index)
cfg.JiayuanAI = TableGetValue(3, 6, index)
cfg.FallEffect = TableGetValue(3, 7, index)
cfg.StayEffect = TableGetValue(3, 8, index)
cfg.CollectFlyEffect = TableGetValue(3, 9, index)
cfg.CollectHitEffect = TableGetValue(3, 10, index)
return cfg
end
dict.count = 202
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- LingWordConfig
local function InitConfig()
local dict = {}
LTConfig.LingWordConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('LingWordConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('LingWordConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Type1 = TableGetValue(7, 0, index)
cfg.Type2 = TableGetValue(7, 1, index)
cfg.Description = TableGetValue(7, 2, index)
return cfg
end
dict.count = 547
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- LingSettingConfig
local function InitConfig()
local dict = {}
LTConfig.LingSettingConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('LingSettingConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('LingSettingConfig')
return cfg
end
dict.count = 0
-- ID常量
-- KeyValue 常量
dict.Peng_Sample1 = 1
dict.Peng_Sample2 = {1,2,3,4}
dict.Peng_Sample3 = {'a','b','c','d'}
dict.Fight_Number = 8
dict.Camera_Distance = 6.5
dict.Camera_Angle = 10
dict.Camera_Y_Offset = 0
dict.Enable_BlurOptimized = false
dict.DepthOfFieldLT_distance = 4
dict.DepthOfFieldLT_smoothness = 5
dict.DepthOfFieldLT_size = 0
dict.DepthOfFieldLT_spread = 1
dict.DogFood_Blue = 1
dict.DogFood_Purple = 75
dict.DogFood_Gold = 1000
dict.FallEffect = 0
dict.StayEffect = 53100459
dict.CollectFlyEffect = 53700021
dict.CollectHitEffect = 53700022
-- 枚举常量
end
InitConfig()
-- LingSettingWordConfig
local function InitConfig()
local dict = {}
LTConfig.LingSettingWordConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('LingSettingWordConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('LingSettingWordConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Type1 = TableGetValue(7, 0, index)
cfg.Type2 = TableGetValue(7, 1, index)
cfg.Description = TableGetValue(7, 2, index)
return cfg
end
dict.count = 547
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- LingSettingXiWuConfig
local function InitConfig()
local dict = {}
LTConfig.LingSettingXiWuConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('LingSettingXiWuConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('LingSettingXiWuConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.BlueScore = TableGetValue(6, 0, index)
cfg.PurpleScore = TableGetValue(6, 1, index)
cfg.GoldScore = TableGetValue(6, 2, index)
return cfg
end
dict.count = 10
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- LingSettingUpgradeConfig
local function InitConfig()
local dict = {}
LTConfig.LingSettingUpgradeConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('LingSettingUpgradeConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('LingSettingUpgradeConfig')
cfg.Id = TableGetValue(3, 0, index)
return cfg
end
dict.count = 150
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- LootFixConfig
local function InitConfig()
local dict = {}
LTConfig.LootFixConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('LootFixConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('LootFixConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.LootType = TableGetValue(2, 0, index)
cfg.LootId = TableGetValue(7, 0, index)
cfg.MinValue = TableGetValue(3, 1, index)
cfg.MaxValue = TableGetValue(3, 2, index)
cfg.OriginDurable = TableGetValue(3, 3, index)
cfg.LootOdd = TableGetValue(3, 4, index)
return cfg
end
dict.count = 657
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- LootWeightConfig
local function InitConfig()
local dict = {}
LTConfig.LootWeightConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('LootWeightConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('LootWeightConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.DropType = TableGetValue(2, 0, index)
cfg.DropId = TableGetValue(7, 0, index)
cfg.MinValue = TableGetValue(3, 1, index)
cfg.MaxValue = TableGetValue(3, 2, index)
cfg.OriginDurable = TableGetValue(3, 3, index)
cfg.Weight = TableGetValue(3, 4, index)
return cfg
end
dict.count = 874
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- LootConfig
local function InitConfig()
local dict = {}
LTConfig.LootConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('LootConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('LootConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.LootGround = TableGetValue(7, 0, index)
return cfg
end
dict.count = 175
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- MailConfig
local function InitConfig()
local dict = {}
LTConfig.MailConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('MailConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('MailConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Addressor = TableGetValue(7, 0, index)
cfg.Title = TableGetValue(7, 1, index)
cfg.Content = TableGetValue(7, 2, index)
cfg.Attach = TableGetValue(11, 0, index)
cfg.AttachNumber = TableGetValue(11, 1, index)
cfg.Money = TableGetValue(3, 1, index)
cfg.Icon = TableGetValue(3, 2, index)
return cfg
end
dict.count = 0
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- MessageConfig
local function InitConfig()
local dict = {}
LTConfig.MessageConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('MessageConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('MessageConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Content = TableGetValue(7, 0, index)
cfg.DisplayMode = TableGetValue(11, 0, index)
cfg.CD = TableGetValue(6, 0, index)
cfg.HideMessageAfter = TableGetValue(6, 1, index)
cfg.ModalBoxButton = TableGetValue(15, 0, index)
cfg.FontSize = TableGetValue(2, 0, index)
cfg.Font = TableGetValue(7, 1, index)
cfg.PanelSize = TableGetValue(14, 0, index)
cfg.PanelPos = TableGetValue(14, 1, index)
cfg.RelativeLayer = TableGetValue(2, 1, index)
return cfg
end
dict.count = 230
-- ID常量
dict.EpNotEnough = 65100100
dict.MpNotEnough = 65100101
dict.SkillCoolDown = 65100102
dict.AcceptQuest = 65100103
dict.CommitQuest = 65100104
dict.QuestItemObtain = 65100106
dict.TeamInviteOK = 65100109
dict.TeamInviteRepeat = 65100110
dict.JoinTeam = 65100111
dict.TeamFull = 65100112
dict.ApplyTeam = 65100114
dict.RefuseTeamApply = 65100115
dict.SomebodyLeaveTeam = 65100116
dict.PlayerHasTeam = 65100118
dict.TeamCaptain = 65100119
dict.ChangeWeapon = 65100120
dict.SameRaidNavError = 65100127
dict.ItemCannotSold = 65100130
dict.ItemInCD = 65100131
dict.SellItem = 65100132
dict.BuyItem = 65100133
dict.BuyBackItem = 65100134
dict.MoneyNotEnough = 65100135
dict.ApplyDenied = 65100142
dict.QuestNotAccept = 65100166
dict.EnergyNotEnough = 65100167
dict.NoCastSkillAim = 65100168
dict.CantnotLoot = 65100169
dict.PackIsFull = 65100170
dict.GetLootOne = 65100171
dict.GetLootX = 65100172
dict.LowEndu = 65100173
dict.NoBuffCastMoveSkill = 65100174
dict.NoBuffCastSkill = 65100175
dict.NoBuffFire = 65100176
dict.NoBuffMove = 65100177
dict.SwaydoorNoLeaveRaid = 65100178
dict.EquitNotYourJob = 65100179
dict.QuestKillEnemyNotFinish = 65100181
dict.QuestKillEnemyFinish = 65100182
dict.TransformStateCannotChangeEquip = 65100191
dict.TransformStateCannotLearnSkill = 65100192
dict.TransformStateCannotLearnMastery = 65100193
dict.QuestTeleportConfirm = 65100194
dict.QuestRewardItemNotEnough = 65100195
dict.OperationForbiddenWhenMounting = 65100209
dict.MountOutOfDate = 65100210
dict.MountGetFeed = 65100211
dict.MountLevelUp = 65100212
dict.GetNewMount = 65100214
dict.ReleaseMount = 65100215
dict.SceneNoMount = 65100216
dict.EmptyMountList = 65100221
dict.BaikeOverCollected = 65100235
dict.RequireLootMode = 65100236
dict.FreeLootMode = 65100237
dict.RequireLootPoint = 65100240
dict.GreedLootPoint = 65100241
dict.LootGiveUp = 65100242
dict.NoMechActivated = 65100243
dict.LootNotEnd = 65100244
dict.GuildCreated = 65100252
dict.QuestCanNotCancel = 65100285
dict.PvpNotInTeam = 65100305
dict.PvpNotTeamLeader = 65100306
dict.PvpAlreadyInBattle = 65100307
dict.NoCastSkillForMode = 65100308
dict.MechNoSkillPanel = 65100311
dict.MechNoHeroPanel = 65100312
dict.PKNotGetLevel = 65100313
dict.TeamCreated = 65100328
dict.LeaveTeam = 65100329
dict.ActivityNeedAuthority = 65100345
dict.TeamJoinOK = 65100376
dict.TeamNewCaptain = 65100377
dict.TeamNumberFull = 65100378
dict.TaskConditions = 65100387
dict.CompleteTask = 65100388
dict.SetDefaultMount = 65100398
dict.PlayerLimit = 65100399
dict.EnterRaidLevelLimited = 65100405
dict.EnterRaidTeamMemberLevelLimited = 65100406
dict.EnterRaidTeamMemberLimited = 65100407
dict.InitialRaidId = 65100423
dict.AlreadyHaveMountSkill = 65100425
dict.TeamLeaderCancelOnly = 65100428
dict.CanNotNavInRaidError = 65100429
dict.CanNotNavError = 65100430
dict.BattleEndLimit = 65100431
dict.ChatMini = 65100439
dict.RolledItem = 65100440
dict.VehicleQuit = 65100442
dict.ActiveAutoFire = 65100445
dict.CloseAutoFire = 65100446
dict.NoAutoFireInScene = 65100447
dict.ActionForbidInVehicle = 65100448
dict.VehicleQuitFail = 65100449
dict.StallBuySuccess = 65100450
dict.QuestPackIsFull = 65100451
dict.CanNotUseItemInState = 65100452
dict.HardRaidModeTeamLimited = 65100516
dict.BreakDownPanelGridFull = 65100517
dict.NoActionInState = 65100518
dict.EnemyVehicleForbid = 65100519
dict.AwesomeWeaponDelete = 65100523
dict.AwesomeWeaponJob = 65100524
dict.AwesomeWeaponCantChange = 65100525
dict.AwesomeWeaponCantDrop = 65100526
dict.IdentifyNotAllow = 65100547
dict.CannotTeleportWithoutBuff = 65100549
dict.MoneyNotEnoughBuyItem = 65100550
dict.FinishActivityTime = 65100552
dict.AwesomeWeaponCantVehicle = 65100553
dict.CantCarry = 65100554
dict.EnhanceTransferNotAllow1 = 65100557
dict.EnhanceTransferNotAllow2 = 65100558
dict.NoJumpInCarry = 65100564
dict.EnterPKScene = 65100565
dict.SetPKMode = 65100566
dict.EnterRaidFailVote = 65100572
dict.TeamRaidTeleportLimit = 65100573
dict.EnterRaidFailOther = 65100574
dict.AcceptOtherGuildQuest = 65100575
dict.TaskPlayerLimitSingle = 65100578
dict.ExpandOpen = 65100579
dict.CanNotOpenTowerPanel = 65100580
dict.NoPackReStallWhenCarry = 65100582
dict.NoFollowInState = 65100583
dict.TransKeybarLock = 65100589
dict.OtherRequestTradeFail = 65100593
dict.CanNotCancelTeamFollow = 65100594
dict.CancelEnterRaid = 65100595
dict.TeamLeaderCancelEnterRaid = 65100596
dict.CannotMoveInTrade = 65100603
dict.RaidPraiseExp = 65100604
dict.OffLinePlayerCannotBeInvitedToTeam = 65100605
dict.TeammateRaidNoInvite = 65100606
dict.ExpelledFromTeam = 65100607
dict.JoinGuild = 65100608
dict.TeamNotExist = 65100609
dict.AlreadyInvitedTeam = 65100610
dict.CaptainDissolutionTeam = 65100611
dict.DissolutionTeam = 65100612
dict.RefuseInToRaid = 65100613
dict.TeamNotOperable = 65100614
dict.TeamRaidMemberLimit = 65100615
dict.TeamTarget = 65100616
dict.TeamNotConformLevel = 65100617
dict.DroppedLeaveTeam = 65100618
dict.TeamMatchFailure = 65100619
dict.TeamRaidResourceNotEnough = 65100620
dict.TeamRaidLevelLimit = 65100621
dict.SoloRaidStateLimit = 65100622
dict.TeamRaidStateLimit = 65100623
dict.TeamMemberOffline = 65100624
dict.RuneRespawn = 65100625
dict.ProtectRaidGorillaShow = 65100628
dict.MaxRaidChanceReached = 65100629
dict.ProtectRaidMisKill = 65100630
dict.EquipmentSell = 65100631
dict.BattleMarkNotEnough = 65100632
dict.PrepareMatchStop = 65100633
dict.PrepareMatchContinue = 65100634
dict.TeammateArenaNoInvite = 65100635
dict.TargetNotInPreparationSite = 65100637
dict.TeamNotInPreparationSite = 65100638
dict.TargetInPreparationSite = 65100639
dict.TeamInPreparationSite = 65100640
dict.TeammateInRaid = 65100641
dict.TeamBeingInvited = 65100642
dict.MatchState = 65100645
dict.PlayerLeaveTeam = 65100646
dict.PlayerApplyTeam = 65100647
dict.Offline = 65100648
dict.Online = 65100649
dict.TeamInvite = 65100650
dict.ObjectLockStart = 65100651
dict.ObjectLockOpen = 65100652
dict.PvpKill = 65100653
dict.PvpKilled = 65100654
dict.ObjectOccupy = 65100655
dict.ObjectHold = 65100656
dict.FlagSubmit = 65100657
dict.CannotLockAttack = 65100659
dict.CannotEnterLeifengTower = 65100660
dict.HZWExp = 65100661
dict.test1 = 65100662
dict.test2 = 65100663
dict.test3 = 65100664
dict.test4 = 65100665
dict.test5 = 65100666
dict.WorldChannelLevelMin = 65100667
dict.MessageCD = 65100668
dict.GetPlayerHurt = 65100669
dict.GetPlayerShield = 65100670
dict.GetPlayreHeal = 65100671
dict.DealPlayerHurt = 65100675
dict.DealPlayerShield = 65100676
dict.DealPlayerHeal = 65100677
dict.MinionGetHurt = 65100678
dict.MinionGetShield = 65100679
dict.MinionGetHeal = 65100680
dict.RecordPoint = 65100681
dict.StartHangUp = 65100682
dict.StopHangUp = 65100683
dict.PauseHangUp = 65100684
dict.RecoverHangUp = 65100685
dict.IntoAttack = 65100686
dict.OutAttack = 65100687
dict.HuzhongwuCount = 5100690
dict.HuzhongwuAnswear = 5100691
dict.HuzhongwuCountAnswear = 5100692
dict.CardGroupChange = 65100693
dict.GetItem = 65100694
dict.ItemHalfwayDrop = 65100695
dict.MonsterGetItemBack = 65100696
dict.NoPickOthersItem = 65100697
dict.YouRoll = 65100698
dict.OtherRoll = 65100699
dict.OtherGetRollItem = 65100700
dict.EpIsNotEnough = 65100701
dict.PvpPlayerNotEnough = 65100702
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- MessageTipsConfig
local function InitConfig()
local dict = {}
LTConfig.MessageTipsConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('MessageTipsConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('MessageTipsConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.MinGrade = TableGetValue(3, 1, index)
cfg.MaxGrade = TableGetValue(3, 2, index)
cfg.Content = TableGetValue(7, 0, index)
return cfg
end
dict.count = 100
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- MessageEventTipsConfig
local function InitConfig()
local dict = {}
LTConfig.MessageEventTipsConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('MessageEventTipsConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('MessageEventTipsConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Event = TableGetValue(7, 0, index)
cfg.Condition = TableGetValue(7, 1, index)
cfg.Interval = TableGetValue(3, 1, index)
cfg.Content = TableGetValue(7, 2, index)
cfg.DisplayMode = TableGetValue(11, 0, index)
cfg.Send = TableGetValue(7, 3, index)
cfg.Set = TableGetValue(7, 4, index)
cfg.HideMessageAfter = TableGetValue(6, 0, index)
cfg.Introductions = TableGetValue(7, 5, index)
cfg.WriteToLog = TableGetValue(7, 6, index)
cfg.ModalBoxButton = TableGetValue(15, 0, index)
return cfg
end
dict.count = 1
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- MessageNewerGuideConfig
local function InitConfig()
local dict = {}
LTConfig.MessageNewerGuideConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('MessageNewerGuideConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('MessageNewerGuideConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Event = TableGetValue(7, 0, index)
cfg.Content = TableGetValue(7, 1, index)
cfg.Mode = TableGetValue(3, 1, index)
return cfg
end
dict.count = 20
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ModelDisplayConfig
local function InitConfig()
local dict = {}
LTConfig.ModelDisplayConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ModelDisplayConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ModelDisplayConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.DefaultEquip1 = TableGetValue(3, 1, index)
cfg.DefaultEquip2 = TableGetValue(3, 2, index)
cfg.DefaultEquip3 = TableGetValue(3, 3, index)
cfg.DefaultEquip4 = TableGetValue(3, 4, index)
cfg.DefaultEquip5 = TableGetValue(3, 5, index)
cfg.DefaultEquip6 = TableGetValue(3, 6, index)
cfg.Vehicle = TableGetValue(3, 7, index)
return cfg
end
dict.count = 15
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- NormalNpcConfig
local function InitConfig()
local dict = {}
LTConfig.NormalNpcConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('NormalNpcConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('NormalNpcConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.NickName = TableGetValue(7, 1, index)
cfg.ModelId = TableGetValue(3, 1, index)
cfg.CanChoose = TableGetValue(1, 0, index)
cfg.Type = TableGetValue(3, 2, index)
cfg.NameDiaplay = TableGetValue(3, 3, index)
cfg.EffectRadius = TableGetValue(6, 0, index)
cfg.Visible = TableGetValue(1, 1, index)
cfg.OnGround = TableGetValue(1, 2, index)
cfg.ButtonType = TableGetValue(3, 4, index)
cfg.ActionGroupId = TableGetValue(3, 5, index)
cfg.StartAction = TableGetValue(3, 6, index)
cfg.FunAction = TableGetValue(3, 7, index)
cfg.ResponseAction = TableGetValue(3, 8, index)
cfg.HeadImage = TableGetValue(3, 9, index)
cfg.Dialog = TableGetValue(11, 0, index)
cfg.Chat = TableGetValue(11, 1, index)
cfg.IsClient = TableGetValue(1, 3, index)
cfg.WayPonitId = TableGetValue(3, 10, index)
cfg.MapIcon = TableGetValue(3, 11, index)
cfg.TopIcon = TableGetValue(3, 12, index)
cfg.SceneID = TableGetValue(3, 13, index)
cfg.MapX = TableGetValue(6, 1, index)
cfg.MapZ = TableGetValue(6, 2, index)
cfg.Angle = TableGetValue(6, 3, index)
cfg.LingNpc = TableGetValue(3, 14, index)
cfg.Camp = TableGetValue(3, 15, index)
cfg.WalkSpeed = TableGetValue(6, 4, index)
cfg.BehaviourId = TableGetValue(3, 16, index)
cfg.BehaviourTreeName = TableGetValue(7, 2, index)
cfg.ClientBehaviourTreeName = TableGetValue(7, 3, index)
cfg.NpcRadiusServer = TableGetValue(6, 5, index)
return cfg
end
dict.count = 5
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- QuestEventquestConfig
local function InitConfig()
local dict = {}
LTConfig.QuestEventquestConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('QuestEventquestConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('QuestEventquestConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.GuideId = TableGetValue(3, 1, index)
cfg.NpcId = TableGetValue(3, 2, index)
cfg.Event = TableGetValue(7, 0, index)
cfg.AIEvent = TableGetValue(7, 1, index)
cfg.ActionZone = TableGetValue(14, 0, index)
return cfg
end
dict.count = 8
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ObjPosConfig
local function InitConfig()
local dict = {}
LTConfig.ObjPosConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ObjPosConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ObjPosConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.ObjId = TableGetValue(3, 1, index)
cfg.Pos = TableGetValue(14, 0, index)
cfg.Rotation = TableGetValue(3, 2, index)
return cfg
end
dict.count = 7306
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- OccurConfig
local function InitConfig()
local dict = {}
LTConfig.OccurConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('OccurConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('OccurConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.DeleyTime = TableGetValue(6, 0, index)
cfg.DullTime = TableGetValue(6, 1, index)
cfg.FadeInTime = TableGetValue(6, 2, index)
cfg.ActionId = TableGetValue(3, 1, index)
cfg.Effect = TableGetValue(11, 0, index)
cfg.EffectDelay = TableGetValue(14, 0, index)
return cfg
end
dict.count = 19
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- PetConfig
local function InitConfig()
local dict = {}
LTConfig.PetConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('PetConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('PetConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Order = TableGetValue(3, 1, index)
cfg.ToyId = TableGetValue(3, 2, index)
cfg.EnemyId = TableGetValue(3, 3, index)
cfg.SummonNum = TableGetValue(3, 4, index)
cfg.TrainNum = TableGetValue(3, 5, index)
cfg.NextRankPetId = TableGetValue(3, 6, index)
return cfg
end
dict.count = 4
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- PetTaskConfig
local function InitConfig()
local dict = {}
LTConfig.PetTaskConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('PetTaskConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('PetTaskConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.TaskIcon = TableGetValue(7, 1, index)
cfg.Time = TableGetValue(3, 1, index)
cfg.RecommendTraits = TableGetValue(7, 2, index)
cfg.TraitsSuccessBuff = TableGetValue(3, 2, index)
cfg.BigSuccessRatio = TableGetValue(3, 3, index)
cfg.SuccessRatio = TableGetValue(3, 4, index)
cfg.BigSuccessLootId = TableGetValue(3, 5, index)
cfg.SuccessLootId = TableGetValue(3, 6, index)
cfg.TaskDescList = TableGetValue(11, 0, index)
cfg.MaxPet = TableGetValue(3, 7, index)
cfg.RewardShow = TableGetValue(7, 3, index)
cfg.RewardQuality = TableGetValue(7, 4, index)
cfg.IsOpen = TableGetValue(1, 0, index)
return cfg
end
dict.count = 3
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- PetTaskDescConfig
local function InitConfig()
local dict = {}
LTConfig.PetTaskDescConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('PetTaskDescConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('PetTaskDescConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.RollTimeMin = TableGetValue(3, 1, index)
cfg.RollTimeMax = TableGetValue(3, 2, index)
cfg.LootId = TableGetValue(3, 3, index)
cfg.RollStory = TableGetValue(15, 0, index)
cfg.RollStoryReward = TableGetValue(15, 1, index)
return cfg
end
dict.count = 59
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- PlayerAIConfig
local function InitConfig()
local dict = {}
LTConfig.PlayerAIConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('PlayerAIConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('PlayerAIConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Ai = TableGetValue(3, 1, index)
cfg.ThinkTime = TableGetValue(6, 0, index)
cfg.RandomThinkTime = TableGetValue(6, 1, index)
cfg.ViewRadius = TableGetValue(6, 2, index)
cfg.LeaveViewRadius = TableGetValue(6, 3, index)
cfg.ClearTargetInRaidByViewRadius = TableGetValue(1, 0, index)
return cfg
end
dict.count = 9
-- ID常量
dict.RobotGuanNing = 71800011
dict.Ghost = 71800012
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- PushConfig
local function InitConfig()
local dict = {}
LTConfig.PushConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('PushConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('PushConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Desc = TableGetValue(7, 0, index)
cfg.Group = TableGetValue(2, 0, index)
return cfg
end
dict.count = 22
-- ID常量
dict.ENERGY_FULL = 12600006
dict.ARRIVED = 12600007
dict.SHOWER = 12600008
dict.SEVENDAY1 = 12600009
dict.SEVENDAY2 = 12600010
dict.SEVENDAY3 = 12600011
dict.SEVENDAY4 = 12600012
dict.SEVENDAY5 = 12600013
dict.SEVENDAY6 = 12600014
dict.SPECIALOFFER1 = 12600015
dict.SPECIALOFFER2 = 12600016
dict.SPECIALOFFER3 = 12600017
dict.ZOMBIECOMING1 = 12600018
dict.ZOMBIECOMING5 = 12600022
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- QuestConfig
local function InitConfig()
local dict = {}
LTConfig.QuestConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('QuestConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('QuestConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.QuestSequence = TableGetValue(3, 1, index)
cfg.QuestName = TableGetValue(7, 0, index)
cfg.Status = TableGetValue(3, 2, index)
cfg.QuestType = TableGetValue(3, 3, index)
cfg.QuestSubType = TableGetValue(3, 4, index)
cfg.RemoteAccpetAbled = TableGetValue(3, 5, index)
cfg.RemoteSumibtAbled = TableGetValue(3, 6, index)
cfg.MinReceiveLevel = TableGetValue(3, 7, index)
cfg.MaxReceiveLevel = TableGetValue(3, 8, index)
cfg.PreviousQuest = TableGetValue(11, 0, index)
cfg.FollowingQuest = TableGetValue(3, 9, index)
cfg.ConflictQuest = TableGetValue(3, 10, index)
cfg.ReceiveNPC = TableGetValue(3, 11, index)
cfg.RemoteReceiveString = TableGetValue(3, 12, index)
cfg.ReceiveString = TableGetValue(3, 13, index)
cfg.SubmitNPC = TableGetValue(3, 14, index)
cfg.SubmitString = TableGetValue(3, 15, index)
cfg.ShowComplete = TableGetValue(3, 16, index)
cfg.ShowHighlight = TableGetValue(1, 0, index)
cfg.ReceiveDescription = TableGetValue(7, 1, index)
cfg.ReceivePostion = TableGetValue(11, 1, index)
cfg.TargetDescription = TableGetValue(7, 2, index)
cfg.TargetPostion = TableGetValue(11, 2, index)
cfg.FinishDescription = TableGetValue(7, 3, index)
cfg.FinishPostion = TableGetValue(11, 3, index)
cfg.AcceptAddBuff = TableGetValue(3, 17, index)
cfg.AcceptBuffTime = TableGetValue(6, 0, index)
cfg.AcceptRemoveBuff = TableGetValue(3, 18, index)
cfg.SubmitAddBuff = TableGetValue(3, 19, index)
cfg.SubmitBuffTime = TableGetValue(6, 1, index)
cfg.SubmitRemoveBuff = TableGetValue(3, 20, index)
cfg.TargetNpcId = TableGetValue(11, 4, index)
cfg.KillTarget = TableGetValue(11, 5, index)
cfg.KillNumber = TableGetValue(11, 6, index)
cfg.CounterTarget = TableGetValue(11, 7, index)
cfg.CounterNumber = TableGetValue(11, 8, index)
cfg.RaidTarget = TableGetValue(3, 21, index)
cfg.ExpReward = TableGetValue(3, 22, index)
cfg.GiftReward = TableGetValue(3, 23, index)
return cfg
end
dict.count = 1
-- ID常量
dict.DailyGuideQuest = 60000126
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- QuestCounterConfig
local function InitConfig()
local dict = {}
LTConfig.QuestCounterConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('QuestCounterConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('QuestCounterConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.Description = TableGetValue(7, 1, index)
return cfg
end
dict.count = 6
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- QuestItemConfig
local function InitConfig()
local dict = {}
LTConfig.QuestItemConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('QuestItemConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('QuestItemConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.Quality = TableGetValue(3, 1, index)
cfg.StackNumber = TableGetValue(3, 2, index)
cfg.SaveNow = TableGetValue(1, 0, index)
cfg.Discard = TableGetValue(1, 1, index)
cfg.ItemType = TableGetValue(3, 3, index)
cfg.SubType = TableGetValue(3, 4, index)
cfg.ItemPicId = TableGetValue(3, 5, index)
cfg.LootTime = TableGetValue(3, 6, index)
cfg.Description = TableGetValue(7, 1, index)
cfg.LootModel = TableGetValue(7, 2, index)
cfg.CastSkill = TableGetValue(3, 7, index)
return cfg
end
dict.count = 1
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- RaceParamConfig
local function InitConfig()
local dict = {}
LTConfig.RaceParamConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('RaceParamConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('RaceParamConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Jiashi_d = TableGetValue(6, 0, index)
cfg.Sheshou_d = TableGetValue(6, 1, index)
cfg.Yishi_d = TableGetValue(6, 2, index)
cfg.Fangshi_d = TableGetValue(6, 3, index)
cfg.Yiren_d = TableGetValue(6, 4, index)
cfg.Meizhe_d = TableGetValue(6, 5, index)
cfg.Xiake_d = TableGetValue(6, 6, index)
cfg.Daoke_d = TableGetValue(6, 7, index)
cfg.Yanshi_d = TableGetValue(6, 8, index)
cfg.Huahun_d = TableGetValue(6, 9, index)
cfg.JiashiMini_d = TableGetValue(6, 10, index)
cfg.SheshouMini_d = TableGetValue(6, 11, index)
cfg.YishiMini_d = TableGetValue(6, 12, index)
cfg.FangshiMini_d = TableGetValue(6, 13, index)
cfg.YirenMini_d = TableGetValue(6, 14, index)
cfg.MeizheMini_d = TableGetValue(6, 15, index)
cfg.XiakeMini_d = TableGetValue(6, 16, index)
cfg.DaokeMini_d = TableGetValue(6, 17, index)
cfg.YanshiMini_d = TableGetValue(6, 18, index)
cfg.HuahunMini_d = TableGetValue(6, 19, index)
cfg.Monster_d = TableGetValue(6, 20, index)
return cfg
end
dict.count = 21
-- ID常量
dict.Jiashi_a = 1
dict.Sheshou_a = 2
dict.Yishi_a = 3
dict.Fangshi_a = 4
dict.Yiren_a = 5
dict.Meizhe_a = 6
dict.Xiake_a = 7
dict.Daoke_a = 8
dict.Yanshi_a = 9
dict.Huahun_a = 10
dict.JiashiMini_a = 11
dict.SheshouMini_a = 12
dict.YishiMini_a = 13
dict.FangshiMini_a = 14
dict.YirenMini_a = 15
dict.MeizheMini_a = 16
dict.XiakeMini_a = 17
dict.DaokeMini_a = 18
dict.YanshiMini_a = 19
dict.HuahunMini_a = 20
dict.Monster_a = 21
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- RaidConfig
local function InitConfig()
local dict = {}
LTConfig.RaidConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('RaidConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('RaidConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.SceneId = TableGetValue(3, 1, index)
cfg.Weight = TableGetValue(3, 2, index)
cfg.Type = TableGetValue(3, 3, index)
cfg.IsClientOnly = TableGetValue(3, 4, index)
cfg.RevivePoint = TableGetValue(8, 0, index)
cfg.ReviveMode = TableGetValue(3, 5, index)
cfg.MaxRaidTime = TableGetValue(2, 0, index)
cfg.Monster = TableGetValue(3, 6, index)
cfg.Tree = TableGetValue(3, 7, index)
cfg.Mineral = TableGetValue(3, 8, index)
cfg.Metal = TableGetValue(3, 9, index)
cfg.Supply = TableGetValue(3, 10, index)
cfg.Pos = TableGetValue(14, 0, index)
cfg.PosNew = TableGetValue(14, 1, index)
cfg.Rotation = TableGetValue(3, 11, index)
cfg.Mod = TableGetValue(7, 0, index)
cfg.RaidType = TableGetValue(3, 12, index)
cfg.ResourceType = TableGetValue(7, 1, index)
cfg.Icon = TableGetValue(7, 2, index)
cfg.Icon_top = TableGetValue(7, 3, index)
cfg.PreviewIcon = TableGetValue(7, 4, index)
cfg.Name = TableGetValue(7, 5, index)
cfg.Desc = TableGetValue(7, 6, index)
cfg.NeedVehicle = TableGetValue(1, 0, index)
cfg.RequireItem = TableGetValue(3, 13, index)
cfg.RequireVehicle = TableGetValue(3, 14, index)
cfg.RequireLevel = TableGetValue(3, 15, index)
cfg.UnlockHint = TableGetValue(3, 16, index)
cfg.HintTitle = TableGetValue(7, 7, index)
cfg.HintContent = TableGetValue(7, 8, index)
cfg.GridPos = TableGetValue(7, 9, index)
cfg.Index = TableGetValue(7, 10, index)
cfg.DestroyTime = TableGetValue(2, 1, index)
cfg.Length = TableGetValue(3, 17, index)
cfg.Width = TableGetValue(3, 18, index)
cfg.CorpseCountDown = TableGetValue(3, 19, index)
cfg.Auto = TableGetValue(3, 20, index)
cfg.HeadBackGround = TableGetValue(7, 11, index)
cfg.MainBackGround = TableGetValue(7, 12, index)
cfg.IsOpen = TableGetValue(1, 1, index)
cfg.ItemPreview = TableGetValue(7, 13, index)
cfg.Rare = TableGetValue(7, 14, index)
cfg.EF = TableGetValue(6, 0, index)
cfg.FF = TableGetValue(6, 1, index)
cfg.WF = TableGetValue(6, 2, index)
cfg.IsBoss = TableGetValue(1, 2, index)
cfg.ShowEnterSceneHint = TableGetValue(1, 3, index)
cfg.PlanetName = TableGetValue(7, 15, index)
cfg.SubType = TableGetValue(3, 21, index)
cfg.Mode = TableGetValue(3, 22, index)
cfg.Rule = TableGetValue(3, 23, index)
cfg.BattleFieldRaidId = TableGetValue(3, 24, index)
cfg.BattlePrepareRaidId = TableGetValue(3, 25, index)
cfg.HasFountain = TableGetValue(1, 4, index)
cfg.BattleSound = TableGetValue(11, 0, index)
cfg.CanPK = TableGetValue(1, 5, index)
cfg.NotRevive = TableGetValue(1, 6, index)
cfg.BirthPoint = TableGetValue(8, 1, index)
cfg.ChapterId = TableGetValue(3, 26, index)
cfg.ChapterNumber = TableGetValue(3, 27, index)
cfg.PreviousRaid = TableGetValue(3, 28, index)
cfg.ButtonCoordinate = TableGetValue(14, 2, index)
cfg.ButtonType = TableGetValue(3, 29, index)
cfg.ShowOpenLevelPress = TableGetValue(1, 7, index)
cfg.RaidSelectImage = TableGetValue(3, 30, index)
cfg.WorldMapPos = TableGetValue(11, 1, index)
cfg.LevelMin = TableGetValue(3, 31, index)
cfg.RaidLevel = TableGetValue(3, 32, index)
cfg.LevelMax = TableGetValue(3, 33, index)
cfg.PlayerCountMin = TableGetValue(3, 34, index)
cfg.PlayerCountMax = TableGetValue(3, 35, index)
cfg.EnterRaidVitaliy = TableGetValue(3, 36, index)
cfg.VitalityRequired = TableGetValue(3, 37, index)
cfg.BattleScoreRecommend = TableGetValue(3, 38, index)
cfg.LootList = TableGetValue(11, 2, index)
cfg.RaidStarId = TableGetValue(11, 3, index)
cfg.QuestId = TableGetValue(3, 39, index)
cfg.BuffTime = TableGetValue(14, 3, index)
cfg.CountType = TableGetValue(3, 40, index)
cfg.CountTime = TableGetValue(6, 3, index)
cfg.ReachMaxTimeRaidSuccess = TableGetValue(1, 8, index)
cfg.GameEndDoNotPetrifyEnemy = TableGetValue(1, 9, index)
cfg.CloseRaidDelayTime = TableGetValue(6, 4, index)
cfg.CameraParameter = TableGetValue(3, 41, index)
cfg.BattleCameraParameters = TableGetValue(11, 4, index)
cfg.UseSkybox = TableGetValue(1, 10, index)
cfg.CameraFarClip = TableGetValue(3, 42, index)
cfg.SceneSoundEffect = TableGetValue(11, 5, index)
cfg.Description = TableGetValue(7, 16, index)
cfg.IsNotStartAction = TableGetValue(1, 11, index)
cfg.IsEndCamera = TableGetValue(1, 12, index)
cfg.AdaptEnemyLvl = TableGetValue(1, 13, index)
cfg.AdaptRaidLvl = TableGetValue(1, 14, index)
cfg.EliteMutateRate = TableGetValue(6, 5, index)
cfg.CloseRaidTime = TableGetValue(3, 43, index)
cfg.BossCount = TableGetValue(2, 2, index)
cfg.EnemyCount = TableGetValue(3, 44, index)
cfg.RaidRecommandTime = TableGetValue(3, 45, index)
cfg.SGrade = TableGetValue(3, 46, index)
cfg.AGrade = TableGetValue(3, 47, index)
cfg.BGrade = TableGetValue(3, 48, index)
cfg.CGrade = TableGetValue(3, 49, index)
cfg.RaidProfitId = TableGetValue(3, 50, index)
cfg.Ai = TableGetValue(3, 51, index)
cfg.InitialInstance = TableGetValue(3, 52, index)
cfg.ServerProcess = TableGetValue(3, 53, index)
cfg.IsLeaveAndExitRaid = TableGetValue(1, 15, index)
cfg.IsForbiddenQuitTeam = TableGetValue(1, 16, index)
cfg.IsForbiddenDismissTeam = TableGetValue(1, 17, index)
cfg.IsForbiddenKickOutTeam = TableGetValue(1, 18, index)
cfg.IsForbidTeamUp = TableGetValue(1, 19, index)
cfg.IsCaptainTakeAllExit = TableGetValue(1, 20, index)
cfg.ForbidFollow = TableGetValue(1, 21, index)
cfg.ForbidAwesomeSkill = TableGetValue(1, 22, index)
cfg.IsDarkAfterDead = TableGetValue(1, 23, index)
cfg.NoShowRaidFailAndChangeView = TableGetValue(1, 24, index)
cfg.RaidSpecificRules = TableGetValue(7, 17, index)
cfg.FearFactorStartId = TableGetValue(3, 54, index)
return cfg
end
dict.count = 74
-- ID常量
dict.Home = 23000100
dict.World = 23000101
dict.neighbor1 = 23000121
dict.neighbor2 = 23000122
dict.BiochemistryLab = 23000124
dict.Pujiacun = 23000103
dict.Detect = 23150038
dict.BattleExperience = 23150039
dict.xinshoustart = 23150042
dict.PreRaid = 23150044
dict.Leifengta = 23150045
dict.MidaoTest = 23150047
dict.LingRaid = 23150050
dict.HouseTest = 23200002
dict.Ladder = 23300001
dict.BattleTest = 23300002
dict.PVPBattle = 23300003
dict.BattlePrepare = 23300004
dict.PVPBattle002 = 23300005
dict.BattlePrepare002 = 23300006
dict.OneOnOne = 23300007
dict.PVPBattle003 = 23300008
dict.BattlePrepare003 = 23300009
dict.AIPvp = 23300010
dict.Leifengta1 = 23300101
dict.Leifengta2 = 23300102
dict.Leifengta3 = 23300103
dict.Leifengta4 = 23300104
dict.Leifengta5 = 23300105
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- RandomGroupConfig
local function InitConfig()
local dict = {}
LTConfig.RandomGroupConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('RandomGroupConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('RandomGroupConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Gather = TableGetValue(11, 0, index)
cfg.Enemy = TableGetValue(11, 1, index)
cfg.Grass = TableGetValue(11, 2, index)
cfg.Weight = TableGetValue(3, 1, index)
return cfg
end
dict.count = 178
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- RandomNameConfig
local function InitConfig()
local dict = {}
LTConfig.RandomNameConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('RandomNameConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('RandomNameConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.NameHead = TableGetValue(7, 0, index)
cfg.NameTail = TableGetValue(7, 1, index)
cfg.Group = TableGetValue(3, 1, index)
return cfg
end
dict.count = 512
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- RandomRaidConfig
local function InitConfig()
local dict = {}
LTConfig.RandomRaidConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('RandomRaidConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('RandomRaidConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Level = TableGetValue(3, 1, index)
cfg.EnergyMin = TableGetValue(2, 0, index)
cfg.EnergyMax = TableGetValue(2, 1, index)
cfg.RaidId = TableGetValue(10, 0, index)
cfg.RandomString = TableGetValue(14, 0, index)
cfg.MaxTime = TableGetValue(2, 2, index)
cfg.StartTime = TableGetValue(7, 0, index)
cfg.EndTime = TableGetValue(7, 1, index)
cfg.Version = TableGetValue(7, 2, index)
return cfg
end
dict.count = 170
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- RobotConfig
local function InitConfig()
local dict = {}
LTConfig.RobotConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('RobotConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('RobotConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.Job = TableGetValue(3, 1, index)
cfg.Ranking = TableGetValue(3, 2, index)
cfg.SkillList = TableGetValue(11, 0, index)
cfg.Level = TableGetValue(3, 3, index)
cfg.WeaponId = TableGetValue(3, 4, index)
cfg.KittyId = TableGetValue(11, 1, index)
cfg.KittyNumber = TableGetValue(11, 2, index)
cfg.Hp = TableGetValue(3, 5, index)
cfg.Ap = TableGetValue(3, 6, index)
cfg.Def = TableGetValue(3, 7, index)
cfg.CritR = TableGetValue(6, 0, index)
cfg.CritDam = TableGetValue(6, 1, index)
cfg.HitR = TableGetValue(6, 2, index)
cfg.DebuffHitR = TableGetValue(6, 3, index)
cfg.DamIncrease = TableGetValue(6, 4, index)
cfg.AntiCritR = TableGetValue(6, 5, index)
cfg.CritDamReduce = TableGetValue(6, 6, index)
cfg.DodgeR = TableGetValue(6, 7, index)
cfg.DebuffResisR = TableGetValue(6, 8, index)
cfg.DamReduce = TableGetValue(6, 9, index)
cfg.RobotScore = TableGetValue(3, 8, index)
return cfg
end
dict.count = 5020
-- ID常量
dict.CommonStart = 1
dict.CommonEnd = 5000
dict.NewbieStart = 5001
dict.NewbieEnd = 5020
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- RuneConfig
local function InitConfig()
local dict = {}
LTConfig.RuneConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('RuneConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('RuneConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.Quality = TableGetValue(3, 1, index)
cfg.StackNumber = TableGetValue(3, 2, index)
cfg.SaveNow = TableGetValue(1, 0, index)
cfg.Discard = TableGetValue(1, 1, index)
cfg.ItemType = TableGetValue(2, 0, index)
cfg.SubType = TableGetValue(2, 1, index)
cfg.ItemPicId = TableGetValue(3, 3, index)
cfg.TC = TableGetValue(3, 4, index)
cfg.LootTime = TableGetValue(3, 5, index)
cfg.LootModel = TableGetValue(7, 1, index)
cfg.RequireLevel = TableGetValue(3, 6, index)
cfg.PickUseRange = TableGetValue(6, 0, index)
cfg.FallEffect = TableGetValue(3, 7, index)
cfg.StayEffect = TableGetValue(3, 8, index)
cfg.CollectFlyEffect = TableGetValue(3, 9, index)
cfg.CollectHitEffect = TableGetValue(3, 10, index)
cfg.DropNameSize = TableGetValue(3, 11, index)
cfg.RandomSubRune = TableGetValue(11, 0, index)
cfg.RandomSpawnSubRune = TableGetValue(11, 1, index)
cfg.VariableSubRune = TableGetValue(11, 2, index)
cfg.VariableRuneTime = TableGetValue(6, 1, index)
cfg.PickupNow = TableGetValue(1, 2, index)
cfg.PickByCamp = TableGetValue(1, 3, index)
return cfg
end
dict.count = 10
-- ID常量
dict.PvpRuneMark = 36100009
dict.GuanningFlagDrop = 36100010
dict.PvpRune2 = 36100013
dict.PvpRune1 = 36100014
dict.PvpRune3 = 36100015
-- KeyValue 常量
-- 枚举常量
dict.ItemTypeType = {}
dict.ItemTypeType.Ling = 1
dict.ItemTypeType.Item = 2
dict.ItemTypeType.Consumable = 3
dict.ItemTypeType.Quest = 4
dict.ItemTypeType.Currency = 5
dict.SubTypeType = {}
dict.SubTypeType.Ling1 = 1
dict.SubTypeType.Ling2 = 2
dict.SubTypeType.Ling3 = 3
dict.SubTypeType.Ling4 = 4
dict.SubTypeType.Ling5 = 5
dict.SubTypeType.Other = 6
dict.SubTypeType.Scroll = 7
dict.SubTypeType.Drug = 11
dict.SubTypeType.Money = 12
dict.SubTypeType.BindMoney = 13
dict.SubTypeType.Acer = 14
dict.SubTypeType.Gift = 15
dict.SubTypeType.Rune = 16
dict.SubTypeType.Quest = 17
dict.SubTypeType.Home = 18
dict.SubTypeType.Fashion = 19
dict.SubTypeType.Guild = 20
dict.SubTypeType.Gm = 21
end
InitConfig()
-- SceneConfig
local function InitConfig()
local dict = {}
LTConfig.SceneConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('SceneConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('SceneConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.SceneFileServer = TableGetValue(7, 1, index)
cfg.SceneRandom = TableGetValue(11, 0, index)
cfg.SceneFileClient = TableGetValue(7, 2, index)
cfg.BgmAudios = TableGetValue(7, 3, index)
cfg.AmbientAudios = TableGetValue(7, 4, index)
cfg.BornPointX = TableGetValue(14, 0, index)
cfg.BornPointY = TableGetValue(14, 1, index)
cfg.EnterPos = TableGetValue(14, 2, index)
cfg.CanMotor = TableGetValue(3, 1, index)
cfg.FieldLength = TableGetValue(3, 2, index)
cfg.FieldEdge = TableGetValue(3, 3, index)
cfg.Gather = TableGetValue(11, 1, index)
cfg.Furniture = TableGetValue(11, 2, index)
cfg.Enemy = TableGetValue(11, 3, index)
cfg.Grass = TableGetValue(11, 4, index)
cfg.Hunger = TableGetValue(3, 4, index)
cfg.Thirst = TableGetValue(3, 5, index)
cfg.HungerFrequency = TableGetValue(3, 6, index)
cfg.MixSound = TableGetValue(6, 0, index)
cfg.BankName = TableGetValue(7, 5, index)
cfg.MixSoundKey = TableGetValue(7, 6, index)
cfg.LoadingPic = TableGetValue(11, 5, index)
cfg.MiniMapPic = TableGetValue(11, 6, index)
cfg.MiniMapScale = TableGetValue(6, 1, index)
cfg.MiniMapPos = TableGetValue(10, 0, index)
cfg.CameraEffect = TableGetValue(2, 0, index)
cfg.EnemyLimit = TableGetValue(3, 7, index)
cfg.FreshTime = TableGetValue(3, 8, index)
cfg.FreshMax = TableGetValue(3, 9, index)
cfg.FreshMin = TableGetValue(3, 10, index)
cfg.EventId = TableGetValue(11, 7, index)
cfg.PatrolPointX = TableGetValue(14, 3, index)
cfg.PatrolPointY = TableGetValue(14, 4, index)
cfg.RobotLimit = TableGetValue(3, 11, index)
cfg.MapEnemyDisplay = TableGetValue(1, 0, index)
cfg.MapPic = TableGetValue(11, 8, index)
cfg.MapPos = TableGetValue(10, 1, index)
cfg.RegionScale = TableGetValue(6, 2, index)
cfg.DeadEnergyCost = TableGetValue(6, 3, index)
cfg.Condition = TableGetValue(3, 12, index)
cfg.ConditionValue = TableGetValue(3, 13, index)
return cfg
end
dict.count = 36
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ScenePortalConfig
local function InitConfig()
local dict = {}
LTConfig.ScenePortalConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ScenePortalConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ScenePortalConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Type = TableGetValue(3, 1, index)
cfg.lockTime = TableGetValue(6, 0, index)
cfg.EffectRadius = TableGetValue(6, 1, index)
cfg.SourceId = TableGetValue(3, 2, index)
cfg.SourcePosition = TableGetValue(8, 0, index)
cfg.TargetId = TableGetValue(11, 0, index)
cfg.TargetPosition = TableGetValue(16, 0, index)
cfg.RaidChapterId = TableGetValue(11, 1, index)
cfg.Model = TableGetValue(7, 0, index)
return cfg
end
dict.count = 0
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- SceneRandomConfig
local function InitConfig()
local dict = {}
LTConfig.SceneRandomConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('SceneRandomConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('SceneRandomConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.RandomGroups = TableGetValue(11, 0, index)
return cfg
end
dict.count = 36
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ShopConfig
local function InitConfig()
local dict = {}
LTConfig.ShopConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ShopConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ShopConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.ShopName = TableGetValue(7, 0, index)
cfg.ShopType = TableGetValue(3, 1, index)
cfg.RelatedId = TableGetValue(11, 0, index)
cfg.CommodityList = TableGetValue(11, 1, index)
cfg.CurrencyItem = TableGetValue(11, 2, index)
return cfg
end
dict.count = 3
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- SketchConfig
local function InitConfig()
local dict = {}
LTConfig.SketchConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('SketchConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('SketchConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.Type = TableGetValue(3, 1, index)
cfg.LimitLevel = TableGetValue(11, 0, index)
cfg.Info = TableGetValue(7, 1, index)
cfg.Length = TableGetValue(3, 2, index)
cfg.Width = TableGetValue(3, 3, index)
cfg.List = TableGetValue(7, 2, index)
cfg.Durable = TableGetValue(3, 4, index)
cfg.DurableCostOnce = TableGetValue(3, 5, index)
cfg.SellPrice = TableGetValue(3, 6, index)
cfg.Res = TableGetValue(7, 3, index)
cfg.BuffList = TableGetValue(11, 1, index)
cfg.PreviewPrb = TableGetValue(7, 4, index)
return cfg
end
dict.count = 4
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- SkillConfig
local function InitConfig()
local dict = {}
LTConfig.SkillConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('SkillConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('SkillConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.AttackType = TableGetValue(3, 1, index)
cfg.CastType = TableGetValue(3, 2, index)
cfg.AnchorRelation = TableGetValue(7, 1, index)
cfg.AnchorDead = TableGetValue(7, 2, index)
cfg.AnchorEntityType = TableGetValue(7, 3, index)
cfg.AnchorCreatureType = TableGetValue(7, 4, index)
cfg.ActionAreaType = TableGetValue(3, 3, index)
cfg.AreaPara1 = TableGetValue(6, 0, index)
cfg.AreaPara2 = TableGetValue(6, 1, index)
cfg.AreaPara3 = TableGetValue(6, 2, index)
cfg.AreaPara4 = TableGetValue(6, 3, index)
cfg.ActionRelation = TableGetValue(7, 5, index)
cfg.ActionDead = TableGetValue(7, 6, index)
cfg.ActionEntityType = TableGetValue(7, 7, index)
cfg.ActionCreatureType = TableGetValue(7, 8, index)
cfg.EffectTarget = TableGetValue(3, 4, index)
cfg.SneakAttack = TableGetValue(6, 4, index)
cfg.SelfDurableReduce = TableGetValue(3, 5, index)
cfg.TargetDurableReduce = TableGetValue(3, 6, index)
cfg.Range = TableGetValue(6, 5, index)
cfg.SelectAreaType = TableGetValue(3, 7, index)
cfg.EffectArea = TableGetValue(6, 6, index)
cfg.SelectedMaxNumber = TableGetValue(3, 8, index)
cfg.FlyEffect = TableGetValue(3, 9, index)
cfg.FlySpeed = TableGetValue(6, 7, index)
cfg.FlyHeightRate = TableGetValue(6, 8, index)
cfg.FixPositionEffect = TableGetValue(3, 10, index)
cfg.FlyLimit = TableGetValue(6, 9, index)
cfg.HurtTemplate = TableGetValue(3, 11, index)
cfg.HideRangeArea = TableGetValue(1, 0, index)
cfg.IsFixedRange = TableGetValue(1, 1, index)
cfg.RangePerCost = TableGetValue(6, 10, index)
cfg.ActionId = TableGetValue(11, 0, index)
cfg.ActionListTime = TableGetValue(14, 0, index)
cfg.ActionTime = TableGetValue(6, 11, index)
cfg.EffectTimes = TableGetValue(14, 1, index)
cfg.EffectIds = TableGetValue(11, 1, index)
cfg.AttackIdlebattle = TableGetValue(3, 12, index)
cfg.Cooldown = TableGetValue(6, 12, index)
cfg.ActionHurtTime = TableGetValue(6, 13, index)
cfg.NoMoveTime = TableGetValue(6, 14, index)
cfg.NoSkillTime = TableGetValue(6, 15, index)
cfg.NoBreakTime = TableGetValue(6, 16, index)
cfg.ChangeDir = TableGetValue(1, 2, index)
cfg.ForceCast = TableGetValue(1, 3, index)
cfg.CutGrassAngle = TableGetValue(3, 13, index)
cfg.CutGrassRadius = TableGetValue(6, 17, index)
cfg.NoBreakAction = TableGetValue(1, 4, index)
cfg.InvincibleState = TableGetValue(3, 14, index)
cfg.InvincibleDelayTime = TableGetValue(6, 18, index)
cfg.InvincibleStateTime = TableGetValue(6, 19, index)
cfg.DetonatorId = TableGetValue(11, 2, index)
cfg.IconId = TableGetValue(3, 15, index)
cfg.AwesomeSkillImage = TableGetValue(3, 16, index)
cfg.AwesomeSkillName = TableGetValue(3, 17, index)
cfg.ColliderOnSkill = TableGetValue(3, 18, index)
cfg.ColliderAfterSkill = TableGetValue(3, 19, index)
cfg.ClientSendTarget = TableGetValue(1, 5, index)
cfg.ActivateSkillGroupId = TableGetValue(3, 20, index)
cfg.ActivateSkillRate = TableGetValue(6, 20, index)
cfg.CameraChangeDelay = TableGetValue(6, 21, index)
cfg.CameraChangeSpeed = TableGetValue(6, 22, index)
cfg.CameraChangeLast = TableGetValue(6, 23, index)
cfg.TargetDistance = TableGetValue(6, 24, index)
cfg.TargetVerticalAngle = TableGetValue(6, 25, index)
cfg.CameraOffset = TableGetValue(8, 0, index)
cfg.ComboSkillId = TableGetValue(3, 21, index)
cfg.CompleteTrigger = TableGetValue(11, 3, index)
cfg.TriggerStartFrame = TableGetValue(11, 4, index)
cfg.TriggerEndFrame = TableGetValue(11, 5, index)
cfg.TriggerKey = TableGetValue(15, 0, index)
cfg.TriggerSkillId = TableGetValue(11, 6, index)
cfg.NextSkillId = TableGetValue(11, 7, index)
cfg.RequireBuffIds = TableGetValue(11, 8, index)
cfg.RequireSkillId = TableGetValue(11, 9, index)
cfg.HitSkillId = TableGetValue(3, 22, index)
cfg.IsHideUi = TableGetValue(1, 6, index)
cfg.HideShieldSlot = TableGetValue(1, 7, index)
cfg.RuneNumber = TableGetValue(3, 23, index)
cfg.RuneTemplate = TableGetValue(11, 10, index)
cfg.RuneDelayTime = TableGetValue(14, 2, index)
cfg.RuneAngle = TableGetValue(14, 3, index)
cfg.RuneInitialOffset = TableGetValue(16, 0, index)
cfg.RuneRandomRadius = TableGetValue(14, 4, index)
cfg.ShowMessageOnBreak = TableGetValue(1, 8, index)
cfg.IsTouchCast = TableGetValue(1, 9, index)
cfg.TouchCastDelay = TableGetValue(6, 26, index)
cfg.LinkEffectId = TableGetValue(3, 24, index)
cfg.LinkEffectDelayTime = TableGetValue(6, 27, index)
cfg.IsEffectConnect = TableGetValue(15, 1, index)
cfg.MouseChangeDir = TableGetValue(3, 25, index)
cfg.KeyChangeDir = TableGetValue(1, 10, index)
cfg.RotationCrossFade = TableGetValue(1, 11, index)
cfg.IsRotating = TableGetValue(1, 12, index)
cfg.EnduCost = TableGetValue(6, 28, index)
cfg.NoShootAfterCast = TableGetValue(1, 13, index)
cfg.NoLockShootTime = TableGetValue(6, 29, index)
cfg.Description = TableGetValue(7, 9, index)
cfg.SkillType = TableGetValue(3, 26, index)
cfg.SingTime = TableGetValue(6, 30, index)
cfg.SkillStateId = TableGetValue(3, 27, index)
cfg.SkillStatFactorId = TableGetValue(11, 11, index)
cfg.SkillStatValue = TableGetValue(14, 5, index)
cfg.SkillStatFactor = TableGetValue(14, 6, index)
cfg.MinHpControl = TableGetValue(3, 28, index)
cfg.AutoLearnSkillId = TableGetValue(11, 12, index)
cfg.RejectSkillGroupId = TableGetValue(11, 13, index)
cfg.RequireLevel = TableGetValue(3, 29, index)
cfg.RequireVolume = TableGetValue(3, 30, index)
cfg.RequireJob = TableGetValue(3, 31, index)
cfg.GoldCost = TableGetValue(3, 32, index)
cfg.ExpCost = TableGetValue(3, 33, index)
cfg.ItemCost = TableGetValue(3, 34, index)
cfg.SkillStrength = TableGetValue(3, 35, index)
cfg.Data = TableGetValue(14, 7, index)
cfg.IsMeleeSkill = TableGetValue(1, 14, index)
cfg.IsTemporary = TableGetValue(1, 15, index)
cfg.PassiveDescription = TableGetValue(7, 10, index)
cfg.UpgradeDescriptionSimple = TableGetValue(7, 11, index)
cfg.UpgradeDescription = TableGetValue(7, 12, index)
cfg.KeyDescription = TableGetValue(7, 13, index)
cfg.BaseSkillGroupId = TableGetValue(3, 36, index)
cfg.UpgradeSkillGroupId = TableGetValue(3, 37, index)
cfg.SuperSkillId = TableGetValue(3, 38, index)
cfg.SuperSkillImage = TableGetValue(3, 39, index)
cfg.SuperSkillProbability = TableGetValue(6, 31, index)
cfg.SuperSkillCD = TableGetValue(3, 40, index)
cfg.NeedLearn = TableGetValue(1, 16, index)
cfg.RequireEp = TableGetValue(3, 41, index)
cfg.InitialDisable = TableGetValue(1, 17, index)
cfg.CdGroup = TableGetValue(3, 42, index)
cfg.CdGroupTime = TableGetValue(6, 32, index)
cfg.ManaCost = TableGetValue(6, 33, index)
cfg.RecoverHardness = TableGetValue(1, 18, index)
cfg.NoRotation = TableGetValue(1, 19, index)
cfg.Hardness = TableGetValue(3, 43, index)
cfg.PauseSpeed = TableGetValue(6, 34, index)
cfg.PauseTime = TableGetValue(6, 35, index)
cfg.PauseStartTime = TableGetValue(6, 36, index)
cfg.SelfThreatReduce = TableGetValue(6, 37, index)
cfg.BombId = TableGetValue(3, 44, index)
cfg.SelfBuffPD = TableGetValue(3, 45, index)
cfg.IsSkeletonCollision = TableGetValue(1, 20, index)
cfg.AniName = TableGetValue(7, 14, index)
cfg.Level = TableGetValue(3, 46, index)
cfg.ServerHitRange = TableGetValue(6, 38, index)
cfg.TowardsAir = TableGetValue(3, 47, index)
cfg.TowardsFriend = TableGetValue(3, 48, index)
cfg.SkillGroupId = TableGetValue(3, 49, index)
cfg.MaxArea = TableGetValue(6, 39, index)
cfg.HealId = TableGetValue(3, 50, index)
cfg.StartPoint = TableGetValue(3, 51, index)
cfg.CreationNumber = TableGetValue(3, 52, index)
cfg.CreationTemplate = TableGetValue(11, 14, index)
cfg.CreationDelayTime = TableGetValue(14, 8, index)
cfg.CreationAngle = TableGetValue(14, 9, index)
cfg.CreationInitialOffset = TableGetValue(16, 1, index)
cfg.RandomRadius = TableGetValue(14, 10, index)
cfg.MoveType = TableGetValue(3, 53, index)
cfg.MoveTime = TableGetValue(6, 40, index)
cfg.MoveDelay = TableGetValue(6, 41, index)
cfg.MoveMinX = TableGetValue(6, 42, index)
cfg.MoveX = TableGetValue(6, 43, index)
cfg.MoveY = TableGetValue(6, 44, index)
cfg.MoveEffect = TableGetValue(3, 54, index)
cfg.MoveData = TableGetValue(14, 11, index)
cfg.MoveOverCreationTemplate = TableGetValue(3, 55, index)
cfg.DispelBuff = TableGetValue(11, 15, index)
cfg.SelfBuff = TableGetValue(3, 56, index)
cfg.SelfBuffRate = TableGetValue(6, 45, index)
cfg.SelfBuffTime = TableGetValue(6, 46, index)
cfg.HealIntervalTime = TableGetValue(6, 47, index)
cfg.SelfDamage = TableGetValue(6, 48, index)
return cfg
end
dict.count = 367
-- ID常量
dict.weaponSkill = 51003201
dict.HealSkill = 51007301
dict.Job2Skill1 = 51078901
dict.Job1Skill3 = 51079401
dict.Job1Skill1 = 51080401
dict.BuffActionState = 51083701
dict.SuperArmorBroken = 51083801
dict.OpenDoorState = 51083901
dict.GatherState = 51084001
dict.TouchState = 51084101
dict.VehicleOn = 51084201
dict.VehicleOff = 51084301
dict.JumpEvent = 51084401
dict.Celebration = 51084501
dict.ShenJian = 51084801
dict.ZhongNu = 51084901
dict.SSRefreshBuff = 51800005
dict.HPPotion = 51890001
dict.HungryDamageSkill = 51940006
dict.Job3Skill3 = 51077101
dict.Job3Skill1 = 51078701
dict.Job3Skill2 = 51079101
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- SuccessiveLoginConfig
local function InitConfig()
local dict = {}
LTConfig.SuccessiveLoginConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('SuccessiveLoginConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('SuccessiveLoginConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Type = TableGetValue(3, 1, index)
cfg.AwardType = TableGetValue(3, 2, index)
cfg.ItemId = TableGetValue(3, 3, index)
cfg.Num = TableGetValue(3, 4, index)
return cfg
end
dict.count = 7
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- TargetNpcConfig
local function InitConfig()
local dict = {}
LTConfig.TargetNpcConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('TargetNpcConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('TargetNpcConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.NickName = TableGetValue(7, 1, index)
cfg.ModelId = TableGetValue(3, 1, index)
cfg.CanChoose = TableGetValue(1, 0, index)
cfg.Type = TableGetValue(3, 2, index)
cfg.NameDiaplay = TableGetValue(3, 3, index)
cfg.EffectRadius = TableGetValue(6, 0, index)
cfg.Visible = TableGetValue(1, 1, index)
cfg.OnGround = TableGetValue(1, 2, index)
cfg.ButtonType = TableGetValue(3, 4, index)
cfg.ActionGroupId = TableGetValue(3, 5, index)
cfg.FunAction = TableGetValue(3, 6, index)
cfg.SingOverAction = TableGetValue(3, 7, index)
cfg.AcquireCounter = TableGetValue(3, 8, index)
cfg.AcquireCounterNumber = TableGetValue(3, 9, index)
cfg.SingTime = TableGetValue(6, 1, index)
cfg.SingLabel = TableGetValue(7, 2, index)
cfg.SingAnnoucement = TableGetValue(3, 10, index)
return cfg
end
dict.count = 0
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- TeamMatchConfig
local function InitConfig()
local dict = {}
LTConfig.TeamMatchConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('TeamMatchConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('TeamMatchConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.ActivityId = TableGetValue(3, 1, index)
cfg.RaidId = TableGetValue(3, 2, index)
cfg.Type = TableGetValue(3, 3, index)
cfg.Sort = TableGetValue(3, 4, index)
cfg.MinLevel = TableGetValue(3, 5, index)
cfg.MaxLevel = TableGetValue(3, 6, index)
cfg.MinDefLevel = TableGetValue(3, 7, index)
cfg.MaxDefLevel = TableGetValue(3, 8, index)
return cfg
end
dict.count = 4
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- TestCaseEnglishNameConfig
local function InitConfig()
local dict = {}
LTConfig.TestCaseEnglishNameConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('TestCaseEnglishNameConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('TestCaseEnglishNameConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.Level = TableGetValue(3, 1, index)
cfg.Type = TableGetValue(2, 0, index)
cfg.Boss = TableGetValue(7, 1, index)
cfg.Select_ZY = TableGetValue(9, 0, index)
cfg.Select_SF = TableGetValue(9, 1, index)
cfg.Select_DK = TableGetValue(9, 2, index)
cfg.Select_JZ = TableGetValue(9, 3, index)
cfg.Select_AI = TableGetValue(7, 2, index)
cfg.Init = TableGetValue(7, 3, index)
cfg.anti = TableGetValue(7, 4, index)
cfg.DataGroup = TableGetValue(11, 0, index)
cfg.Data2 = TableGetValue(10, 0, index)
return cfg
end
dict.count = 23
-- ID常量
dict.aa1 = 12300021
dict.aa2 = 12300022
dict.aa3 = 12300023
dict.aa4 = 12300024
dict.aa5 = 12300025
dict.aa6 = 12300026
dict.aa7 = 12300027
dict.aa8 = 12300028
dict.aa9 = 12300029
dict.aa10 = 12300030
dict.aa11 = 12300031
dict.aa12 = 12300032
dict.aa13 = 12300033
dict.aa14 = 12300034
dict.aa15 = 12300035
dict.aa16 = 12300036
dict.aa18 = 12300038
dict.bb1 = 12300039
dict.aa20 = 12300040
dict.aa21 = 12300041
dict.aa22 = 12300042
dict.aa23 = 12300043
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- TestCaseOtherSheetConfig
local function InitConfig()
local dict = {}
LTConfig.TestCaseOtherSheetConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('TestCaseOtherSheetConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('TestCaseOtherSheetConfig')
cfg.Drop1 = {}
cfg.Drop1.a = TableGetValue(2, 1, index)
cfg.Drop1.b = TableGetValue(2, 2, index)
do
cfg.Drop2 = {}
local a = TableGetValue(10, 1, index)
local b = TableGetValue(10, 2, index)
for i = 1, #a do
cfg.Drop2[i] = {
a = a[i],
b = b[i],
}
end
end
cfg.Date1 = {}
cfg.Date1.year = TableGetValue(2, 3, index)
cfg.Date1.month = TableGetValue(2, 4, index)
cfg.Date1.day = TableGetValue(2, 5, index)
cfg.Date1.hour = TableGetValue(2, 6, index)
cfg.Date1.minute = TableGetValue(2, 7, index)
cfg.Date1.second = TableGetValue(2, 8, index)
do
cfg.Date2 = {}
local year = TableGetValue(10, 3, index)
local month = TableGetValue(10, 4, index)
local day = TableGetValue(10, 5, index)
local hour = TableGetValue(10, 6, index)
local minute = TableGetValue(10, 7, index)
local second = TableGetValue(10, 8, index)
for i = 1, #year do
cfg.Date2[i] = {
year = year[i],
month = month[i],
day = day[i],
hour = hour[i],
minute = minute[i],
second = second[i],
}
end
end
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.Sex1 = TableGetValue(2, 0, index)
cfg.Label1 = TableGetValue(7, 1, index)
return cfg
end
dict.count = 9
-- ID常量
-- KeyValue 常量
-- 枚举常量
dict.Sex1Type = {}
dict.Sex1Type.Male = 100
dict.Sex1Type.Female = 101
end
InitConfig()
-- TestCaseSunWuKongConfig
local function InitConfig()
local dict = {}
LTConfig.TestCaseSunWuKongConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('TestCaseSunWuKongConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('TestCaseSunWuKongConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.WhereUse = TableGetValue(10, 0, index)
cfg.WhereUse2 = TableGetValue(11, 0, index)
cfg.Field1 = TableGetValue(6, 0, index)
return cfg
end
dict.count = 3
-- ID常量
dict.aa1 = 12500079
dict.aa2 = 12500080
dict.aa3 = 12500081
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- TreasureClassConfig
local function InitConfig()
local dict = {}
LTConfig.TreasureClassConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('TreasureClassConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('TreasureClassConfig')
return cfg
end
dict.count = 0
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- TreasureClassPartConfig
local function InitConfig()
local dict = {}
LTConfig.TreasureClassPartConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('TreasureClassPartConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('TreasureClassPartConfig')
cfg.Id = TableGetValue(3, 0, index)
return cfg
end
dict.count = 150
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- TreasureClassLingFullDistributionConfig
local function InitConfig()
local dict = {}
LTConfig.TreasureClassLingFullDistributionConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('TreasureClassLingFullDistributionConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('TreasureClassLingFullDistributionConfig')
cfg.Id = TableGetValue(3, 0, index)
return cfg
end
dict.count = 150
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- TreasureClassFullDistributionConfig
local function InitConfig()
local dict = {}
LTConfig.TreasureClassFullDistributionConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('TreasureClassFullDistributionConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('TreasureClassFullDistributionConfig')
cfg.Id = TableGetValue(3, 0, index)
return cfg
end
dict.count = 150
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- TransformationConfig
local function InitConfig()
local dict = {}
LTConfig.TransformationConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('TransformationConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('TransformationConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.ModelId = TableGetValue(3, 1, index)
cfg.HeadImage = TableGetValue(3, 2, index)
cfg.HideSkill = TableGetValue(1, 0, index)
cfg.KeepPassiveSkill = TableGetValue(1, 1, index)
cfg.SkillId = TableGetValue(11, 0, index)
cfg.IsRStick = TableGetValue(1, 2, index)
cfg.IsShowWeapon = TableGetValue(1, 3, index)
cfg.PassiveSkillId = TableGetValue(11, 1, index)
cfg.EpType = TableGetValue(3, 3, index)
cfg.Ep = TableGetValue(6, 0, index)
cfg.EpReg = TableGetValue(6, 1, index)
cfg.EpBattleReg = TableGetValue(6, 2, index)
cfg.ReplaceStats = TableGetValue(1, 4, index)
cfg.Hardness = TableGetValue(3, 4, index)
cfg.Mass = TableGetValue(3, 5, index)
cfg.Hp = TableGetValue(6, 3, index)
cfg.HpReg = TableGetValue(6, 4, index)
cfg.Mp = TableGetValue(6, 5, index)
cfg.MpReg = TableGetValue(6, 6, index)
cfg.BreakPower = TableGetValue(6, 7, index)
cfg.Speed = TableGetValue(6, 8, index)
cfg.CritR = TableGetValue(6, 9, index)
cfg.DamMin = TableGetValue(6, 10, index)
cfg.DamMax = TableGetValue(6, 11, index)
cfg.AP = TableGetValue(6, 12, index)
cfg.Armor = TableGetValue(6, 13, index)
cfg.SpeedOnly = TableGetValue(1, 5, index)
cfg.CdRemain = TableGetValue(1, 6, index)
cfg.RecoverType = TableGetValue(3, 6, index)
cfg.UITemplate = TableGetValue(3, 7, index)
cfg.ChangeCameraDistance = TableGetValue(6, 14, index)
cfg.ChangeVerticalAngle = TableGetValue(2, 0, index)
cfg.ChangeHorizonAngle = TableGetValue(2, 1, index)
cfg.ChangeTargetFixed = TableGetValue(8, 0, index)
cfg.AddSkillRangeRate = TableGetValue(6, 15, index)
return cfg
end
dict.count = 2
-- ID常量
dict.zhongnu = 63100039
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- TrapConfig
local function InitConfig()
local dict = {}
LTConfig.TrapConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('TrapConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('TrapConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.EntityType = TableGetValue(2, 0, index)
cfg.EnemyClassType = TableGetValue(3, 1, index)
cfg.UnitSelect = TableGetValue(3, 2, index)
cfg.LockTargetPreference = TableGetValue(11, 0, index)
cfg.Camp = TableGetValue(3, 3, index)
cfg.GeneralModelId = TableGetValue(3, 4, index)
cfg.OpIcon = TableGetValue(7, 1, index)
cfg.BehaviourId = TableGetValue(3, 5, index)
cfg.BehaviourTreeName = TableGetValue(7, 2, index)
cfg.ClientBehaviourTreeName = TableGetValue(7, 3, index)
cfg.WalkSpeed = TableGetValue(6, 0, index)
cfg.RunSpeed = TableGetValue(6, 1, index)
cfg.Dam = TableGetValue(6, 2, index)
cfg.MagDam = TableGetValue(6, 3, index)
cfg.PhyDef = TableGetValue(6, 4, index)
cfg.MagDef = TableGetValue(6, 5, index)
cfg.Hp = TableGetValue(6, 6, index)
cfg.Mp = TableGetValue(6, 7, index)
cfg.AP = TableGetValue(6, 8, index)
cfg.SkillLevelRatio = TableGetValue(6, 9, index)
cfg.CommonAttack = TableGetValue(3, 6, index)
cfg.BuildingAttack = TableGetValue(3, 7, index)
cfg.AttackDelayTime = TableGetValue(6, 10, index)
cfg.AttackSpeed = TableGetValue(6, 11, index)
cfg.TrapType = TableGetValue(3, 8, index)
cfg.TrapTime = TableGetValue(6, 12, index)
cfg.TrapActionInterval = TableGetValue(6, 13, index)
cfg.TrapCollisionRadius = TableGetValue(6, 14, index)
cfg.MiniMapIcon = TableGetValue(7, 4, index)
return cfg
end
dict.count = 1
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- TutorialConfig
local function InitConfig()
local dict = {}
LTConfig.TutorialConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('TutorialConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('TutorialConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Index = TableGetValue(7, 0, index)
cfg.Level = TableGetValue(2, 0, index)
cfg.GuideId = TableGetValue(3, 1, index)
cfg.MaxEffectLevel = TableGetValue(3, 2, index)
return cfg
end
dict.count = 20
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- TutorialStepConfig
local function InitConfig()
local dict = {}
LTConfig.TutorialStepConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('TutorialStepConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('TutorialStepConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.ControlName = TableGetValue(7, 0, index)
cfg.ControlSize = TableGetValue(7, 1, index)
cfg.PointDirect = TableGetValue(2, 0, index)
cfg.Description = TableGetValue(7, 2, index)
cfg.Key = TableGetValue(1, 0, index)
cfg.HasMask = TableGetValue(1, 1, index)
cfg.CompleteModel = TableGetValue(7, 3, index)
cfg.Keyrelated = TableGetValue(7, 4, index)
cfg.character_location = TableGetValue(2, 1, index)
return cfg
end
dict.count = 53
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- TriggerRobotConfig
local function InitConfig()
local dict = {}
LTConfig.TriggerRobotConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('TriggerRobotConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('TriggerRobotConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.RobotGroup = TableGetValue(11, 0, index)
return cfg
end
dict.count = 240
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- UnitSelectConfig
local function InitConfig()
local dict = {}
LTConfig.UnitSelectConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('UnitSelectConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('UnitSelectConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Self = TableGetValue(1, 0, index)
cfg.SelfGroup = TableGetValue(1, 1, index)
cfg.TeamMate = TableGetValue(1, 2, index)
cfg.Friend = TableGetValue(1, 3, index)
cfg.Enemy = TableGetValue(1, 4, index)
cfg.Neutral = TableGetValue(1, 5, index)
cfg.Player = TableGetValue(1, 6, index)
cfg.SuiCong = TableGetValue(1, 7, index)
cfg.Boss = TableGetValue(1, 8, index)
cfg.Monster = TableGetValue(1, 9, index)
cfg.Floor = TableGetValue(1, 10, index)
cfg.Sky = TableGetValue(1, 11, index)
cfg.FurnitureChest = TableGetValue(1, 12, index)
cfg.FurnitureBench = TableGetValue(1, 13, index)
cfg.FurnitureSemifinished = TableGetValue(1, 14, index)
cfg.Building = TableGetValue(1, 15, index)
cfg.BuildingGround = TableGetValue(1, 16, index)
cfg.Arm = TableGetValue(1, 17, index)
cfg.Living = TableGetValue(1, 18, index)
cfg.Death = TableGetValue(1, 19, index)
return cfg
end
dict.count = 53
-- ID常量
dict.CMinion = 102
dict.CSelfGroup = 1
dict.EnemyAll = 2
dict.CEnemyArmy = 3
dict.CEnemyPlayer = 4
dict.EnemyPlayerAndSuiCong = 5
dict.GroundAllEnemy = 6
dict.AirAllEnemy = 7
dict.GetBoss = 8
dict.GMHostile = 9
dict.CAll = 10
dict.CEnemy = 11
dict.NotPeople = 12
dict.SuiCongAndMonster = 13
dict.FriendexSelf = 14
dict.MySelf = 15
dict.FriendDeath = 16
dict.FriendSuicong = 17
dict.MySelfAndMySuiCong = 18
dict.GroundEnemyPlayerAndSuiCong = 19
dict.MySelfGroup = 20
dict.MySelfAndMyteamPlayer = 21
dict.Allunit = 23
dict.All = 99
dict.AFriend = 100
dict.ASelf = 101
dict.Minion = 102
dict.MinionAndPlayer = 103
dict.FriendExSelf = 104
dict.FriendPlayer = 105
dict.FriendPlayerExSelf = 106
dict.TeammatePlayer = 107
dict.TeammatePlayerExSelf = 108
dict.Master = 109
dict.FirendMinion = 110
dict.AEnemy = 200
dict.EnemyExBoss = 201
dict.EnemyBuilding = 202
dict.EnemyArmy = 203
dict.EnemyGround = 204
dict.EnemyAir = 205
dict.EnemyMonster = 206
dict.EnemyPlayer = 207
dict.EnemyMinionMonster = 208
dict.FriendMinion = 209
dict.CorpseAll = 300
dict.CorpseFriend = 301
dict.CorpseFriendPlayer = 302
dict.AllIncludeCorpse = 303
dict.CorpseEnemy = 304
dict.CorpseMonster = 305
dict.APlayer = 400
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- UnitStateConfig
local function InitConfig()
local dict = {}
LTConfig.UnitStateConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('UnitStateConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
-- 二维表访问
local td_fields = {}
td_fields[1] = 'Move'
td_fields[2] = 'Gather'
td_fields[3] = 'Skill'
td_fields[4] = 'Touch'
td_fields[5] = 'ExitRaid'
td_fields[6] = 'Transform'
td_fields[7] = 'Death'
td_fields[8] = 'Fight'
td_fields[9] = 'SwitchScene'
td_fields[10] = 'TeamFollow'
td_fields[11] = 'Stiff'
td_fields[12] = 'NoSkill'
td_fields[13] = 'NoMove'
td_fields[14] = 'Dizzy'
td_fields[15] = 'BreakSkill'
td_fields[16] = 'Invisible'
td_fields[17] = 'UseCard'
td_fields[18] = 'UseItem'
td_fields[19] = 'Taunt'
td_fields[20] = 'Float'
td_fields[21] = 'FanYin'
td_fields[22] = 'LockTarget'
td_fields[23] = 'BuffEffectNoSafe'
td_fields[24] = 'CanSing'
td_fields[25] = 'CanSneak'
td_fields[26] = 'StandUp'
td_fields[27] = 'CanShower'
td_fields[28] = 'CanMount'
td_fields[29] = 'CanSleep'
dict.GetUInt = function(id, col)
local cfg = dict.GetConfig(id)
return cfg[td_fields[col]]
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('UnitStateConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.UnitStateNote = TableGetValue(7, 0, index)
cfg.Move = TableGetValue(3, 1, index)
cfg.Gather = TableGetValue(3, 2, index)
cfg.Skill = TableGetValue(3, 3, index)
cfg.Touch = TableGetValue(3, 4, index)
cfg.ExitRaid = TableGetValue(3, 5, index)
cfg.Transform = TableGetValue(3, 6, index)
cfg.Death = TableGetValue(3, 7, index)
cfg.Fight = TableGetValue(3, 8, index)
cfg.SwitchScene = TableGetValue(3, 9, index)
cfg.TeamFollow = TableGetValue(3, 10, index)
cfg.Stiff = TableGetValue(3, 11, index)
cfg.NoSkill = TableGetValue(3, 12, index)
cfg.NoMove = TableGetValue(3, 13, index)
cfg.Dizzy = TableGetValue(3, 14, index)
cfg.BreakSkill = TableGetValue(3, 15, index)
cfg.Invisible = TableGetValue(3, 16, index)
cfg.UseCard = TableGetValue(3, 17, index)
cfg.UseItem = TableGetValue(3, 18, index)
cfg.Taunt = TableGetValue(3, 19, index)
cfg.Float = TableGetValue(3, 20, index)
cfg.FanYin = TableGetValue(3, 21, index)
cfg.LockTarget = TableGetValue(3, 22, index)
cfg.BuffEffectNoSafe = TableGetValue(3, 23, index)
cfg.CanSing = TableGetValue(3, 24, index)
cfg.CanSneak = TableGetValue(3, 25, index)
cfg.StandUp = TableGetValue(3, 26, index)
cfg.CanShower = TableGetValue(3, 27, index)
cfg.CanMount = TableGetValue(3, 28, index)
cfg.CanSleep = TableGetValue(3, 29, index)
return cfg
end
dict.count = 38
-- ID常量
dict.NormalS = 0
dict.DeadS = 1
dict.LeaveS = 2
dict.GatherS = 4
dict.TeleportS = 5
dict.TransformS = 6
dict.FightS = 8
dict.StiffS = 9
dict.Chaos = 10
dict.NoSkillS = 11
dict.NoMoveS = 12
dict.MultiKillS = 16
dict.FollowTeamS = 17
dict.TauntS = 18
dict.BlindS = 19
dict.SuspendS = 21
dict.InvisibleS = 22
dict.PvpRebirthProtectS = 23
dict.InvincibleS = 24
dict.MoveS = 25
dict.DizzyS = 26
dict.GoHomeS = 27
dict.MovingCastSkill = 28
dict.InPeaceAreaS = 29
dict.FloatS = 30
dict.FanYinS = 31
dict.MianYinS = 32
dict.HuzhongwuSit = 33
dict.CastSkill = 34
dict.SheshouZhongnu = 35
dict.SheshouJueji = 36
dict.Observe = 37
dict.AutoAttMode = 38
dict.SingSkill = 39
dict.Sneak = 40
dict.Shower = 41
dict.Mount = 42
dict.Dialoging = 43
dict.Sleep = 44
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- VehicleConfig
local function InitConfig()
local dict = {}
LTConfig.VehicleConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('VehicleConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('VehicleConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.VehicleName = TableGetValue(7, 0, index)
cfg.ModelId = TableGetValue(3, 1, index)
cfg.Weight = TableGetValue(3, 2, index)
cfg.Weight_1_0_51 = TableGetValue(3, 3, index)
cfg.VehicleRange = TableGetValue(6, 0, index)
cfg.VehicleTime = TableGetValue(3, 4, index)
cfg.NoRotationInTank = TableGetValue(1, 0, index)
cfg.FixLowbodyRotation = TableGetValue(1, 1, index)
cfg.LockViewInTank = TableGetValue(1, 2, index)
cfg.IsChangeDir = TableGetValue(1, 3, index)
cfg.IsVehicleReuse = TableGetValue(1, 4, index)
cfg.IsBuffClear = TableGetValue(1, 5, index)
cfg.VehicleMode = TableGetValue(3, 5, index)
cfg.RiderPose = TableGetValue(3, 6, index)
cfg.OnAction = TableGetValue(3, 7, index)
cfg.OffAction = TableGetValue(3, 8, index)
cfg.VehicleOnAction = TableGetValue(3, 9, index)
cfg.VehicleOffAction = TableGetValue(3, 10, index)
cfg.BeforeRideActionGroup = TableGetValue(3, 11, index)
cfg.HasAction = TableGetValue(1, 6, index)
cfg.HasMechAction = TableGetValue(1, 7, index)
cfg.WeaponId = TableGetValue(3, 12, index)
cfg.VisionFocusChange = TableGetValue(8, 0, index)
cfg.TargetDistance = TableGetValue(3, 13, index)
cfg.FogDistance = TableGetValue(6, 1, index)
cfg.TargetVerticalAngle = TableGetValue(2, 0, index)
cfg.TargetHorizonAngle = TableGetValue(2, 1, index)
cfg.IsFixHorizonAngle = TableGetValue(1, 8, index)
cfg.SmoothingSpeed = TableGetValue(6, 2, index)
cfg.SmoothingTime = TableGetValue(6, 3, index)
cfg.OffVehiclePosition = TableGetValue(16, 0, index)
cfg.TransformationId = TableGetValue(3, 14, index)
cfg.VehicleSpeed = TableGetValue(6, 4, index)
cfg.ItemID = TableGetValue(7, 1, index)
return cfg
end
dict.count = 2
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- VoiceOrderConfig
local function InitConfig()
local dict = {}
LTConfig.VoiceOrderConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('VoiceOrderConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('VoiceOrderConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Name = TableGetValue(7, 0, index)
cfg.Order = TableGetValue(3, 1, index)
return cfg
end
dict.count = 15
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- WayPointsConfig
local function InitConfig()
local dict = {}
LTConfig.WayPointsConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('WayPointsConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('WayPointsConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Type = TableGetValue(3, 1, index)
cfg.Points = TableGetValue(16, 0, index)
cfg.Speed = TableGetValue(6, 0, index)
cfg.Sequence = TableGetValue(11, 0, index)
cfg.PatrolMinRadius = TableGetValue(6, 1, index)
cfg.PatrolMaxRadius = TableGetValue(6, 2, index)
cfg.IdleAction = TableGetValue(11, 1, index)
cfg.IdleActionIntervalMin = TableGetValue(14, 0, index)
cfg.IdleActionIntervalMax = TableGetValue(14, 1, index)
return cfg
end
dict.count = 17
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- WorldMapConfig
local function InitConfig()
local dict = {}
LTConfig.WorldMapConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('WorldMapConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('WorldMapConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.RaidId = TableGetValue(3, 1, index)
cfg.Icon = TableGetValue(7, 0, index)
cfg.OriginValue = TableGetValue(2, 0, index)
cfg.Max = TableGetValue(2, 1, index)
cfg.FreshRate = TableGetValue(2, 2, index)
cfg.MaxFresh = TableGetValue(2, 3, index)
return cfg
end
dict.count = 27
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- WorldMoveFuncConfig
local function InitConfig()
local dict = {}
LTConfig.WorldMoveFuncConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('WorldMoveFuncConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('WorldMoveFuncConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Distance = TableGetValue(3, 1, index)
cfg.Energy = TableGetValue(3, 2, index)
cfg.Fuel = TableGetValue(3, 3, index)
cfg.WalkTime = TableGetValue(3, 4, index)
cfg.RunTime = TableGetValue(3, 5, index)
cfg.MotorTime = TableGetValue(3, 6, index)
return cfg
end
dict.count = 200
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- DialogActionsDialogConfig
local function InitConfig()
local dict = {}
LTConfig.DialogActionsDialogConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('DialogActionsDialogConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('DialogActionsDialogConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.Type = TableGetValue(3, 1, index)
cfg.PositionID1 = TableGetValue(3, 2, index)
cfg.Drawing = TableGetValue(7, 0, index)
cfg.DrawingBG = TableGetValue(7, 1, index)
cfg.Expression = TableGetValue(7, 2, index)
cfg.PositionID2 = TableGetValue(3, 3, index)
cfg.RightDrawing = TableGetValue(7, 3, index)
cfg.RightDrawingBG = TableGetValue(7, 4, index)
cfg.RightExpression = TableGetValue(7, 5, index)
cfg.Name = TableGetValue(7, 6, index)
cfg.NextDialog = TableGetValue(3, 4, index)
cfg.DialogStayTime = TableGetValue(6, 0, index)
cfg.CoverBG = TableGetValue(7, 7, index)
cfg.HideCover = TableGetValue(1, 0, index)
cfg.Message = TableGetValue(7, 8, index)
return cfg
end
dict.count = 391
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- ExpressionPostionsExpressionPositionsConfig
local function InitConfig()
local dict = {}
LTConfig.ExpressionPostionsExpressionPositionsConfig = dict
dict._cache = {}
dict.GetConfig = function(id) return _GetConfig(dict, id) end
dict.Load = function(id)
TableLoadTable('ExpressionPostionsExpressionPositionsConfig')
local index = TableGetIndex(id)
if index < 0 then return nil end
return dict.LoadAt(index)
end
dict.LoadAt = function(index)
local cfg = {}
TableLoadTable('ExpressionPostionsExpressionPositionsConfig')
cfg.Id = TableGetValue(3, 0, index)
cfg.LeftX = TableGetValue(3, 1, index)
cfg.LeftY = TableGetValue(3, 2, index)
cfg.RightX = TableGetValue(3, 3, index)
cfg.RightY = TableGetValue(3, 4, index)
return cfg
end
dict.count = 4
-- ID常量
-- KeyValue 常量
-- 枚举常量
end
InitConfig()
-- 合并表
local function InitConfig()
local dict = {}
LTConfig.GeneralNpcConfig = dict
dict.GetConfig = function (id)
local cfg = nil
cfg = LTConfig.GatherNpcConfig.GetConfig(id) if cfg ~= nil then return cfg end
cfg = LTConfig.TargetNpcConfig.GetConfig(id) if cfg ~= nil then return cfg end
end
end
InitConfig()
local function InitConfig()
local dict = {}
LTConfig.BattleAIConfig = dict
dict.GetConfig = function (id)
local cfg = nil
cfg = LTConfig.EnemyAIConfig.GetConfig(id) if cfg ~= nil then return cfg end
cfg = LTConfig.PlayerAIConfig.GetConfig(id) if cfg ~= nil then return cfg end
end
end
InitConfig()
local function InitConfig()
local dict = {}
LTConfig.GeneralBuildingConfig = dict
dict.GetConfig = function (id)
local cfg = nil
cfg = LTConfig.BuildingConfig.GetConfig(id) if cfg ~= nil then return cfg end
cfg = LTConfig.FurnitureConfig.GetConfig(id) if cfg ~= nil then return cfg end
end
end
InitConfig()
-- 清空缓存
function ClearConfigCache()
LTConfig.ActionConfig._cache = {}
LTConfig.ActivityConfig._cache = {}
LTConfig.ArenaConfig._cache = {}
LTConfig.AttributeNameConfig._cache = {}
LTConfig.BattleIndicatorConfig._cache = {}
LTConfig.BlockConfig._cache = {}
LTConfig.BlueprintConfig._cache = {}
LTConfig.BombConfig._cache = {}
LTConfig.BuildingConfig._cache = {}
LTConfig.BuildingRustConfig._cache = {}
LTConfig.BuffConfig._cache = {}
LTConfig.CameraParameterConfig._cache = {}
LTConfig.CameraShakeConfig._cache = {}
LTConfig.ChatConfig._cache = {}
LTConfig.ColorConfig._cache = {}
LTConfig.CommodityConfig._cache = {}
LTConfig.ConditionPushGiftConfig._cache = {}
LTConfig.ConsumableConfig._cache = {}
LTConfig.ConsumableGiftConfig._cache = {}
LTConfig.CountryCodeConfig._cache = {}
LTConfig.CreationConfig._cache = {}
LTConfig.DestructibleObjConfig._cache = {}
LTConfig.DetonatorConfig._cache = {}
LTConfig.DialogConfig._cache = {}
LTConfig.DeadTipsConfig._cache = {}
LTConfig.EffectConfig._cache = {}
LTConfig.EnemyConfig._cache = {}
LTConfig.EnemyAIConfig._cache = {}
LTConfig.EquipConfig._cache = {}
LTConfig.ErrorCodeConfig._cache = {}
LTConfig.ExamConfig._cache = {}
LTConfig.ExpressionConfig._cache = {}
LTConfig.ExpressionFrameConfig._cache = {}
LTConfig.EventConfig._cache = {}
LTConfig.ExchangeConfig._cache = {}
LTConfig.FurnitureConfig._cache = {}
LTConfig.FurnitureFormulaConfig._cache = {}
LTConfig.GameConfig._cache = {}
LTConfig.GatherConfig._cache = {}
LTConfig.GatherNpcConfig._cache = {}
LTConfig.GeneralModelConfig._cache = {}
LTConfig.GovernNpcConfig._cache = {}
LTConfig.GrowthConfig._cache = {}
LTConfig.GuideConfig._cache = {}
LTConfig.HouseConfig._cache = {}
LTConfig.HurtEffectConfig._cache = {}
LTConfig.HurtStiffConfig._cache = {}
LTConfig.ImageConfig._cache = {}
LTConfig.InteractFurnitureParaConfig._cache = {}
LTConfig.ItemConfig._cache = {}
LTConfig.ItemDropMonsterDropConfig._cache = {}
LTConfig.ItemDropDropTypeConfig._cache = {}
LTConfig.ItemDropLimitiedDropConfig._cache = {}
LTConfig.ItemDropDropSubTypeConfig._cache = {}
LTConfig.ItemDropConfig._cache = {}
LTConfig.ItemDropColorDistributionConfig._cache = {}
LTConfig.JobConfig._cache = {}
LTConfig.JobStateConfig._cache = {}
LTConfig.LevelExpConfig._cache = {}
LTConfig.LanguageConfig._cache = {}
LTConfig.LingConfig._cache = {}
LTConfig.LingWordConfig._cache = {}
LTConfig.LingSettingConfig._cache = {}
LTConfig.LingSettingWordConfig._cache = {}
LTConfig.LingSettingXiWuConfig._cache = {}
LTConfig.LingSettingUpgradeConfig._cache = {}
LTConfig.LootFixConfig._cache = {}
LTConfig.LootWeightConfig._cache = {}
LTConfig.LootConfig._cache = {}
LTConfig.MailConfig._cache = {}
LTConfig.MessageConfig._cache = {}
LTConfig.MessageTipsConfig._cache = {}
LTConfig.MessageEventTipsConfig._cache = {}
LTConfig.MessageNewerGuideConfig._cache = {}
LTConfig.ModelDisplayConfig._cache = {}
LTConfig.NormalNpcConfig._cache = {}
LTConfig.QuestEventquestConfig._cache = {}
LTConfig.ObjPosConfig._cache = {}
LTConfig.OccurConfig._cache = {}
LTConfig.PetConfig._cache = {}
LTConfig.PetTaskConfig._cache = {}
LTConfig.PetTaskDescConfig._cache = {}
LTConfig.PlayerAIConfig._cache = {}
LTConfig.PushConfig._cache = {}
LTConfig.QuestConfig._cache = {}
LTConfig.QuestCounterConfig._cache = {}
LTConfig.QuestItemConfig._cache = {}
LTConfig.RaceParamConfig._cache = {}
LTConfig.RaidConfig._cache = {}
LTConfig.RandomGroupConfig._cache = {}
LTConfig.RandomNameConfig._cache = {}
LTConfig.RandomRaidConfig._cache = {}
LTConfig.RobotConfig._cache = {}
LTConfig.RuneConfig._cache = {}
LTConfig.SceneConfig._cache = {}
LTConfig.ScenePortalConfig._cache = {}
LTConfig.SceneRandomConfig._cache = {}
LTConfig.ShopConfig._cache = {}
LTConfig.SketchConfig._cache = {}
LTConfig.SkillConfig._cache = {}
LTConfig.SuccessiveLoginConfig._cache = {}
LTConfig.TargetNpcConfig._cache = {}
LTConfig.TeamMatchConfig._cache = {}
LTConfig.TestCaseEnglishNameConfig._cache = {}
LTConfig.TestCaseOtherSheetConfig._cache = {}
LTConfig.TestCaseSunWuKongConfig._cache = {}
LTConfig.TreasureClassConfig._cache = {}
LTConfig.TreasureClassPartConfig._cache = {}
LTConfig.TreasureClassLingFullDistributionConfig._cache = {}
LTConfig.TreasureClassFullDistributionConfig._cache = {}
LTConfig.TransformationConfig._cache = {}
LTConfig.TrapConfig._cache = {}
LTConfig.TutorialConfig._cache = {}
LTConfig.TutorialStepConfig._cache = {}
LTConfig.TriggerRobotConfig._cache = {}
LTConfig.UnitSelectConfig._cache = {}
LTConfig.UnitStateConfig._cache = {}
LTConfig.VehicleConfig._cache = {}
LTConfig.VoiceOrderConfig._cache = {}
LTConfig.WayPointsConfig._cache = {}
LTConfig.WorldMapConfig._cache = {}
LTConfig.WorldMoveFuncConfig._cache = {}
LTConfig.DialogActionsDialogConfig._cache = {}
LTConfig.ExpressionPostionsExpressionPositionsConfig._cache = {}
LTConfig.GeneralNpcConfig._cache = {}
LTConfig.BattleAIConfig._cache = {}
LTConfig.GeneralBuildingConfig._cache = {}
end
