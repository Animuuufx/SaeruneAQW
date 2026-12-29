// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//Avatar

package 
{
    import flash.filters.GlowFilter;
    import flash.display.MovieClip;
    import flash.display.Loader;
    import flash.utils.Dictionary;
    import flash.events.Event;
    import flash.events.IOErrorEvent;
    import flash.events.SecurityErrorEvent;
    import flash.utils.getDefinitionByName;
    import flash.net.URLRequest;
    import flash.utils.getTimer;

    public class Avatar 
    {

        private static const NAME_GLOW:GlowFilter = new GlowFilter(0, 1, 3, 3, 64, 1);
        private static const LOADABLE_SLOTS:Array = ["Weapon", "he", "ba", "ar", "co", "pe", "mi"];

        public var morphMC:MovieClip;
        public var rootClass:*;
        public var uid:int;
        public var pMC:MovieClip;
        public var pnm:String;
        public var objData:Object = null;
        public var dataLeaf:Object = {};
        public var guild:Object = {};
        public var npcType:String = "player";
        public var target:* = null;
        public var targets:Object = {};
        public var isMyAvatar:Boolean = false;
        public var friends:Array = [];
        public var classes:Array;
        public var factions:Array = [];
        public var bank:Array;
        public var items:Array;
        public var houseitems:Array;
        public var tempitems:Array = [];
        public var bitData:Boolean = false;
        public var strFrame:String = "";
        public var petMC:PetMC;
        private var petLoader:Loader = null;
        public var sLinkPet:String = "";
        public var friendsLoaded:Number;
        public var strProj:String = "";
        public var invLoaded:Boolean = false;
        private var pendingEquipment:Dictionary = new Dictionary();
        public var firstLoad:Boolean = true;
        private var isInitializingEquipment:Boolean = false;
        private var specialAnimation:Object = new Object();
        public var equipOrder:Array = [];
        public var isCharPage:Boolean = false;
        public var isCameraTool:Boolean = false;
        public var isWorldCamera:Boolean = false;
        public var filtered_list:Array;
        public var boosts:Object = {
            "dmgall":[0, ""],
            "undead":[0, ""],
            "human":[0, ""],
            "chaos":[0, ""],
            "dragonkin":[0, ""],
            "orc":[0, ""],
            "drakath":[0, ""],
            "elemental":[0, ""],
            "cp":[0, ""],
            "gold":[0, ""],
            "rep":[0, ""],
            "exp":[0, ""]
        };

        public function Avatar(_arg_1:MovieClip)
        {
            this.rootClass = _arg_1;
        }

        public function initAvatar(obj:Object):*
        {
            var sES2:* = undefined;
            var sES:* = undefined;
            trace(("[Avatar] initAvatar: " + this.pnm));
            this.isMyAvatar = (this.uid == this.rootClass.sfc.myUserId);
            var world:* = this.rootClass.world;
            var uoLeaf:* = world.uoTree[this.pnm];
            this.objData = obj.data;
            if (("intGold" in this.objData))
            {
                this.objData.intGold = Number(this.objData.intGold);
            };
            if (("intCoins" in this.objData))
            {
                this.objData.intCoins = Number(this.objData.intCoins);
            };
            if (("dUpgExp" in this.objData))
            {
                this.objData.dUpgExp = this.rootClass.stringToDate(this.objData.dUpgExp);
            };
            if (("dMutedTill" in this.objData))
            {
                this.objData.dMutedTill = this.rootClass.stringToDate(this.objData.dMutedTill);
            };
            if (("dCreated" in this.objData))
            {
                this.objData.dCreated = this.rootClass.stringToDate(this.objData.dCreated);
            };
            this.dataLeaf.intSP = 100;
            this.pMC.strGender = this.objData.strGender;
            try
            {
                this.updateRep();
                this.pMC.updateName();
            }
            catch(e:Error)
            {
                trace(("[Avatar] ERR initAvatar rep/name: " + e.message));
            };
            try
            {
                var staffPrefix:String = String(this.objData.sStaffPrefix == null ? "" : this.objData.sStaffPrefix);
                var staffLabelColor:String = String(this.objData.sStaffLabelColor == null ? "FFFFFF" : this.objData.sStaffLabelColor).replace("#", "");
                if (staffLabelColor.length == 6 && /^[0-9A-Fa-f]{6}$/.test(staffLabelColor) && (staffPrefix.length > 0 || Number(this.objData.bStaff) == 1))
                {
                    this.pMC.pname.ti.textColor = uint("0x" + staffLabelColor);
                    this.pMC.pname.filters = [NAME_GLOW];
                }
                else
                {
                    if (this.isUpgraded())
                    {
                        this.pMC.pname.ti.textColor = 9229823;
                    };
                    this.pMC.pname.filters = [NAME_GLOW];
                };
                if (this.objData.guild != null)
                {
                    this.pMC.pname.tg.text = (("< " + String(this.objData.guild.Name)) + " >");
                };
                this.pMC.ignore.visible = this.rootClass.chatF.isIgnored(obj.data.strUsername);
            }
            catch(e:Error)
            {
                trace(("[Avatar] ERR initAvatar cosmetics: " + e.message));
            };
            if (this.firstLoad)
            {
                if (this.isMyAvatar)
                {
                    this.isInitializingEquipment = true;
                    this.pendingEquipment = new Dictionary();
                    if (this.objData.eqp != null)
                    {
                        for (sES2 in this.objData.eqp)
                        {
                            if (this.objData.eqp[sES2] != null)
                            {
                                if (!((sES2 == "ar") && (!(this.objData.eqp.co == null))))
                                {
                                    if (LOADABLE_SLOTS.indexOf(sES2) >= 0)
                                    {
                                        this.pendingEquipment[sES2] = true;
                                    };
                                };
                            };
                        };
                    };
                    this.pendingEquipment["Hair"] = true;
                };
                if (this.objData.eqp != null)
                {
                    for (sES in this.objData.eqp)
                    {
                        if (this.objData.eqp[sES] != null)
                        {
                            try
                            {
                                this.loadMovieAtES(sES, this.objData.eqp[sES].sFile, this.objData.eqp[sES].sLink);
                                this.updateItemAnimation(this.objData.eqp[sES].sMeta);
                            }
                            catch(e:Error)
                            {
                                trace(((("[Avatar] ERR initAvatar equip load: " + sES) + " ") + e.message));
                                if (isMyAvatar)
                                {
                                    markEquipmentLoaded(sES);
                                };
                            };
                        };
                    };
                };
                try
                {
                    this.pMC.loadHair();
                }
                catch(e:Error)
                {
                    trace(("[Avatar] ERR initAvatar hair load: " + e.message));
                    if (isMyAvatar)
                    {
                        markEquipmentLoaded("Hair");
                    };
                };
                if (this.isMyAvatar)
                {
                    this.isInitializingEquipment = false;
                    this.checkLoadComplete();
                };
            };
            this.bitData = true;
            if (((world.strAreaName.toLowerCase().indexOf("magicmeadow") == 0) || (world.strAreaName.toLowerCase().indexOf("magicmeaderp") == 0)))
            {
                this.swapMorphs(true);
            };
        }

        public function swapMorphs(_arg_1:Boolean):void
        {
            var _local_2:*;
            var _local_3:Class;
            if (_arg_1)
            {
                if (((!(this.morphMC == null)) && (!(this.morphMC.parent == null))))
                {
                    MovieClip(this.morphMC.parent).removeChild(this.morphMC);
                    this.morphMC = null;
                };
                _local_2 = this.rootClass.getInterface("pony_engine");
                _local_2 = _local_2.getChildAt(0);
                switch (this.pMC.strGender)
                {
                    case "F":
                        _local_3 = (_local_2.FemalePonyMC() as Class);
                        break;
                    default:
                        _local_3 = (_local_2.MalePonyMC() as Class);
                };
                this.morphMC = new (_local_3)();
                this.pMC.addChild(this.morphMC);
                this.morphMC.name = "morphMC";
                this.morphMC.x = 0;
                this.morphMC.y = 0;
                this.morphMC.scaleX = (this.morphMC.scaleX * ((this.pMC.mcChar.scaleX < 0) ? -1 : 1));
                this.morphMC.visible = true;
                this.pMC.mcChar.visible = false;
            }
            else
            {
                this.morphMC.visible = false;
                this.pMC.mcChar.visible = true;
            };
        }

        public function loadMovieAtES(_arg_1:*, _arg_2:*, _arg_3:*):void
        {
            if (((this.pMC.isRasterized) && (!(_arg_1 == "pe"))))
            {
                if ((((this.isMyAvatar) && (this.firstLoad)) && (!(this.pendingEquipment[_arg_1] == null))))
                {
                    this.markEquipmentLoaded(_arg_1);
                };
                return;
            };
            if ((((((this.isMyAvatar) && (!(this.invLoaded))) && (!(_arg_1 == null))) && (!(_arg_1 == "pe"))) && (LOADABLE_SLOTS.indexOf(_arg_1) >= 0)))
            {
                if (((((_arg_1 == "ar") && (!(this.objData == null))) && (!(this.objData.eqp == null))) && (!(this.objData.eqp.co == null))))
                {
                    trace("[Avatar] loadMovieAtES: skip ar registration, co exists");
                }
                else
                {
                    if (this.pendingEquipment[_arg_1] == null)
                    {
                        this.pendingEquipment[_arg_1] = true;
                        trace(((("[Avatar] loadMovieAtES: registered pending " + _arg_1) + " total ") + this.getPendingEquipmentCount()));
                    };
                };
            };
            if (_arg_1 != null)
            {
                switch (_arg_1)
                {
                    case "Weapon":
                        this.pMC.loadWeapon(_arg_2, _arg_3);
                        return;
                    case "he":
                        this.pMC.loadHelm(_arg_2, _arg_3);
                        return;
                    case "ba":
                        this.pMC.loadCape(_arg_2, _arg_3);
                        return;
                    case "ar":
                        if ((((!(this.objData == null)) && (!(this.objData.eqp == null))) && (!(this.objData.eqp.co == null))))
                        {
                            trace("[Avatar] loadMovieAtES: skip ar load, co exists");
                            return;
                        };
                        this.pMC.loadClass(_arg_2, _arg_3);
                        return;
                    case "co":
                        this.pMC.loadArmor(_arg_2, _arg_3);
                        return;
                    case "pe":
                        this.loadPet();
                        return;
                    case "mi":
                        this.pMC.loadMisc(_arg_2, _arg_3);
                        return;
                };
            };
        }

        public function unloadMovieAtES(_arg_1:*):void
        {
            if (((this.pMC.isRasterized) && (!(_arg_1 == "pe"))))
            {
                return;
            };
            if (_arg_1 != null)
            {
                switch (_arg_1)
                {
                    case "he":
                        this.pMC.mcChar.head.helm.visible = false;
                        if (((this.pMC.helmBackHair) && (this.pMC.bBackHair)))
                        {
                            this.pMC.helmBackHair = false;
                            this.pMC.loadHair();
                        }
                        else
                        {
                            this.pMC.mcChar.head.hair.visible = true;
                            this.pMC.mcChar.backhair.visible = this.pMC.bBackHair;
                            if (this == this.rootClass.world.myAvatar)
                            {
                                this.rootClass.showPortrait(this);
                            };
                            if (this == this.rootClass.world.myAvatar.target)
                            {
                                this.rootClass.showPortraitTarget(this);
                            };
                        };
                        return;
                    case "ba":
                        this.pMC.mcChar.cape.visible = false;
                        return;
                    case "pe":
                        this.unloadPet();
                        return;
                    case "co":
                        this.pMC.loadClass(this.objData.eqp["ar"].sFile, this.objData.eqp["ar"].sLink);
                        return;
                    case "mi":
                        this.pMC.cShadow.visible = false;
                        this.pMC.shadow.alpha = 1;
                        return;
                };
            };
        }

        public function loadPet():void
        {
            var airCls:Class;
            if ((((((this.rootClass.world.doLoadPet(this)) && (!(this.objData == null))) && (!(this.objData.eqp == null))) && (!(this.objData.eqp["pe"] == null))) && (this.rootClass.world.CHARS.contains(this.pMC))))
            {
                if (((this.petMC == null) || (!(this.petMC))))
                {
                    this.petMC = new PetMC();
                    this.petMC.mouseEnabled = (this.petMC.mouseChildren = false);
                    this.petMC.WORLD = this.rootClass.world;
                    this.petMC.pAV = this;
                };
                if (this.petLoader != null)
                {
                    try
                    {
                        this.petLoader.contentLoaderInfo.removeEventListener(Event.COMPLETE, this.onLoadPetComplete);
                        this.petLoader.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR, this.onLoadPetError);
                        this.petLoader.contentLoaderInfo.removeEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onLoadPetError);
                        this.petLoader.close();
                        this.petLoader.unloadAndStop(true);
                    }
                    catch(e:Error)
                    {
                    };
                    this.petLoader = null;
                };
                airCls = null;
                try
                {
                    airCls = (getDefinitionByName("types.AirLoader") as Class);
                }
                catch(e:Error)
                {
                };
                this.petLoader = ((airCls != null) ? new (airCls)() : new Loader());
                this.petLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, this.onLoadPetComplete, false, 0, true);
                this.petLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, this.onLoadPetError, false, 0, true);
                this.petLoader.contentLoaderInfo.addEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onLoadPetError, false, 0, true);
                try
                {
                    this.petLoader.load(new URLRequest(this.rootClass.vswf((this.rootClass.getFilePath() + this.objData.eqp["pe"].sFile))), this.rootClass.world.loaderC);
                }
                catch(e:Error)
                {
                    onLoadPetError(null);
                    return;
                };
            }
            else
            {
                if (((this.isMyAvatar) && (this.firstLoad)))
                {
                    this.markEquipmentLoaded("pe");
                };
            };
        }

        private function onLoadPetError(_arg_1:Event):void
        {
            trace("[Avatar] ERR onLoadPetError: pet load failed");
            this.unloadPet();
            if (((this.isMyAvatar) && (this.firstLoad)))
            {
                this.markEquipmentLoaded("pe");
            };
        }

        public function onLoadPetComplete(e:Event):void
        {
            var AssetClass:Class;
            try
            {
                AssetClass = (this.rootClass.world.loaderD.getDefinition(this.objData.eqp["pe"].sLink) as Class);
                this.petMC.removeChildAt(1);
                this.petMC.mcChar = MovieClip(this.petMC.addChildAt(new (AssetClass)(), 1));
                this.petMC.mcChar.name = "mc";
            }
            catch(e:Error)
            {
                trace(("[Avatar] ERR onLoadPetComplete: " + e.message));
            };
            if (((this.isMyAvatar) && (this.firstLoad)))
            {
                this.markEquipmentLoaded("pe");
            };
            if (((!(this.isMyAvatar)) && (this.rootClass.world.hideOtherPets)))
            {
                return;
            };
            if (((!(this.isMyAvatar)) && (((this.pMC == null) || (!(this.pMC.visible))) || (!(this.rootClass.world.CHARS.contains(this.pMC))))))
            {
                return;
            };
            if (((!(this.dataLeaf == null)) && (this.dataLeaf.strFrame == this.rootClass.world.strFrame)))
            {
                if (((this.petMC.stage == null) && (this.petMC.getChildByName("defaultmc") == null)))
                {
                    MovieClip(this.rootClass.world.CHARS.addChild(this.petMC)).name = ("pet_" + this.uid);
                };
                this.petMC.scale(this.pMC.mcChar.scaleY);
                this.petPos();
            };
        }

        public function petPos():void
        {
            this.petMC.x = (this.pMC.x - 20);
            this.petMC.y = (this.pMC.y + 5);
        }

        public function unloadPet():void
        {
            if (this.petMC != null)
            {
                if (this.petMC.stage != null)
                {
                    this.rootClass.world.CHARS.removeChild(this.petMC);
                };
                if (this.petMC.fClose != null)
                {
                    this.petMC.fClose();
                };
                this.petMC = null;
            };
            if (this.petLoader != null)
            {
                try
                {
                    this.petLoader.contentLoaderInfo.removeEventListener(Event.COMPLETE, this.onLoadPetComplete);
                    this.petLoader.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR, this.onLoadPetError);
                    this.petLoader.contentLoaderInfo.removeEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onLoadPetError);
                    this.petLoader.close();
                    this.petLoader.unloadAndStop(true);
                }
                catch(e:Error)
                {
                };
                this.petLoader = null;
            };
        }

        public function cleanup():void
        {
            this.unloadPet();
            this.target = null;
            this.targets = null;
            this.objData = null;
            this.dataLeaf = null;
            this.guild = null;
            this.friends = null;
            this.classes = null;
            this.factions = null;
            this.bank = null;
            this.items = null;
            this.houseitems = null;
            this.tempitems = null;
            this.equipOrder = null;
            this.pendingEquipment = null;
            this.pMC = null;
            this.morphMC = null;
            this.rootClass = null;
        }

        public function showMC():void
        {
            if (this.pMC != null)
            {
                if ((((!(this.isMyAvatar)) && (!(this.dataLeaf == null))) && (!(this.dataLeaf.strFrame == this.rootClass.world.strFrame))))
                {
                    return;
                };
                if (this.rootClass.world.TRASH.contains(this.pMC))
                {
                    this.rootClass.world.CHARS.addChild(this.rootClass.world.TRASH.removeChild(this.pMC));
                }
                else
                {
                    if (!this.rootClass.world.CHARS.contains(this.pMC))
                    {
                        this.rootClass.world.CHARS.addChild(this.pMC);
                    };
                };
                this.pMC.visible = true;
                if ((this.pMC is AvatarMC))
                {
                    AvatarMC(this.pMC).resumeHidden();
                };
                if (((this.rootClass.world.bPvP) && (this.pMC.mcChar.onMove)))
                {
                    this.pMC.calculateNewPxPy();
                    if (((!(this.pMC.px == 0)) && (!(this.pMC.py == 0))))
                    {
                        this.pMC.mcChar.gotoAndPlay("Walk");
                        this.pMC.walkTo(this.pMC.tx, this.pMC.ty, this.pMC.sp);
                    };
                };
                this.showPetMC();
            };
        }

        public function hideMC():void
        {
            if (this.pMC != null)
            {
                this.pMC.visible = false;
                if ((this.pMC is AvatarMC))
                {
                    AvatarMC(this.pMC).pauseHidden();
                };
                this.hidePetMC();
            };
        }

        public function showPetMC():void
        {
            if ((((!(this.isMyAvatar)) && (!(this.dataLeaf == null))) && (!(this.dataLeaf.strFrame == this.rootClass.world.strFrame))))
            {
                return;
            };
            if (((!(this.isMyAvatar)) && (((this.pMC == null) || (!(this.pMC.visible))) || (!(this.rootClass.world.CHARS.contains(this.pMC))))))
            {
                return;
            };
            if (this.petMC == null)
            {
                this.loadPet();
            }
            else
            {
                if (((this.petMC.stage == null) && (this.petMC.getChildByName("defaultmc") == null)))
                {
                    this.rootClass.world.CHARS.addChild(this.petMC);
                    this.petMC.scale(this.pMC.mcChar.scaleY);
                    this.petPos();
                }
                else
                {
                    if (this.petMC.stage != null)
                    {
                        this.petMC.scale(this.pMC.mcChar.scaleY);
                        this.petPos();
                        this.petMC.visible = true;
                        this.petMC.resumeHidden();
                    };
                };
            };
        }

        public function hidePetMC():void
        {
            if (((!(this.petMC == null)) && (!(this.petMC.stage == null))))
            {
                this.petMC.visible = false;
                this.petMC.pauseHidden();
            };
        }

        public function initFactions(_arg_1:Array):void
        {
            var _local_2:int;
            if (_arg_1 == null)
            {
                this.factions = [];
            }
            else
            {
                this.factions = _arg_1;
                _local_2 = 0;
                while (_local_2 < this.factions.length)
                {
                    this.initFaction(this.factions[_local_2]);
                    _local_2++;
                };
            };
        }

        public function addFaction(_arg_1:Object):void
        {
            if (((!(_arg_1 == null)) && (!(this.factions == null))))
            {
                this.factions.push(_arg_1);
                this.initFaction(_arg_1);
            };
        }

        public function addRep(_arg_1:int, _arg_2:int, _arg_3:int=0):void
        {
            var _local_5:int;
            var _local_6:String;
            var _local_4:* = this.getFaction(_arg_1);
            if (_local_4 != null)
            {
                _local_5 = _local_4.iRank;
                _local_4.iRep = (_local_4.iRep + _arg_2);
                this.initFaction(_local_4);
                if (_local_4.iRank > _local_5)
                {
                    this.rankUp(_local_4.sName, _local_4.iRank);
                    this.rootClass.FB_showFeedDialog("Rank Up!", (((("reached Rank " + _local_4.iRank) + " for ") + _local_4.sName) + " Reputation in AQWorlds!"), "aqw-rankup.jpg");
                };
                _local_6 = "";
                if (_arg_3 > 0)
                {
                    _local_6 = ((" + " + _arg_3) + "(Bonus)");
                };
                this.rootClass.chatF.pushMsg("server", ((((("Reputation for " + _local_4.sName) + " increased by ") + (_arg_2 - _arg_3)) + _local_6) + "."), "SERVER", "", 0);
            };
        }

        public function initFaction(_arg_1:*):void
        {
            _arg_1.iRep = int(_arg_1.iRep);
            _arg_1.iRank = this.rootClass.getRankFromPoints(_arg_1.iRep);
            _arg_1.iRepToRank = 0;
            if (_arg_1.iRank < this.rootClass.iRankMax)
            {
                _arg_1.iRepToRank = (this.rootClass.arrRanks[_arg_1.iRank] - this.rootClass.arrRanks[(_arg_1.iRank - 1)]);
            };
            _arg_1.iSpillRep = (_arg_1.iRep - this.rootClass.arrRanks[(_arg_1.iRank - 1)]);
        }

        public function getRep(_arg_1:Object):int
        {
            var _local_2:* = this.getFaction(_arg_1);
            return ((_local_2 == null) ? 0 : _local_2.iRep);
        }

        public function getFaction(_arg_1:Object):Object
        {
            return ((isNaN(Number(_arg_1))) ? this.getFactionByName(String(_arg_1)) : this.getFactionByID(int(_arg_1)));
        }

        private function getFactionByID(_arg_1:int):Object
        {
            var _local_2:int;
            while (_local_2 < this.factions.length)
            {
                if (this.factions[_local_2].FactionID == _arg_1)
                {
                    return (this.factions[_local_2]);
                };
                _local_2++;
            };
            return (null);
        }

        private function getFactionByName(_arg_1:String):Object
        {
            var _local_2:int;
            while (_local_2 < this.factions.length)
            {
                if (this.factions[_local_2].sName == _arg_1)
                {
                    return (this.factions[_local_2]);
                };
                _local_2++;
            };
            return (null);
        }

        public function initFriendsList(_arg_1:Array):void
        {
            if (_arg_1 != null)
            {
                this.friends = _arg_1;
            };
        }

        public function addFriend(_arg_1:Object):void
        {
            if (_arg_1 != null)
            {
                this.friends.push(_arg_1);
                if (this.rootClass.ui.mcOFrame.currentLabel == "Idle")
                {
                    this.rootClass.ui.mcOFrame.update();
                };
            };
        }

        public function updateFriend(_arg_1:Object):void
        {
            var _local_2:int;
            if (_arg_1 != null)
            {
                _local_2 = 0;
                while (_local_2 < this.friends.length)
                {
                    if (this.friends[_local_2].ID == _arg_1.ID)
                    {
                        this.friends[_local_2] = _arg_1;
                        break;
                    };
                    _local_2++;
                };
                if (this.rootClass.ui.mcOFrame.currentLabel == "Idle")
                {
                    this.rootClass.ui.mcOFrame.update();
                };
            };
        }

        public function deleteFriend(_arg_1:int):void
        {
            var _local_2:int;
            while (_local_2 < this.friends.length)
            {
                if (this.friends[_local_2].ID == _arg_1)
                {
                    this.friends.splice(_local_2, 1);
                    break;
                };
                _local_2++;
            };
            if (this.rootClass.ui.mcOFrame.currentLabel == "Idle")
            {
                this.rootClass.ui.mcOFrame.update();
            };
        }

        public function isFriend(_arg_1:int):Boolean
        {
            var _local_2:* = 0;
            while (_local_2 < this.friends.length)
            {
                if (this.friends[_local_2].ID == _arg_1)
                {
                    return (true);
                };
                _local_2++;
            };
            return (false);
        }

        public function isFriendName(_arg_1:String):Boolean
        {
            var _local_2:* = 0;
            while (_local_2 < this.friends.length)
            {
                if (this.friends[_local_2].sName.toLowerCase() == _arg_1.toLowerCase())
                {
                    return (true);
                };
                _local_2++;
            };
            return (false);
        }

        internal function initGuild(_arg_1:Object):void
        {
            this.guild = _arg_1;
            if (_arg_1 != null)
            {
                this.pMC.pname.tg.text = (("< " + String(_arg_1.Name)) + " >");
                if (this.isMyAvatar)
                {
                    this.rootClass.chatF.chn.guild.act = 1;
                };
                this.objData.guild = _arg_1;
                this.syncSelfGuildRank(_arg_1);
            };
        }

        public function updateGuild(_arg_1:Object):void
        {
            this.objData.guild = _arg_1;
            if (this.objData.guild != null)
            {
                this.pMC.pname.tg.text = (("< " + String(this.objData.guild.Name)) + " >");
            }
            else
            {
                this.pMC.pname.tg.text = "";
            };
            this.syncSelfGuildRank(_arg_1);
            if (((!(_arg_1 == null)) && (this.isMyAvatar)))
            {
                this.updateGuildInfo();
            };
        }

        internal function syncSelfGuildRank(_arg_1:Object):void
        {
            var _local_2:Object;
            if (((!(this.isMyAvatar)) || (this.objData == null)))
            {
                return;
            };
            if (_arg_1 == null)
            {
                this.objData.guildRank = 0;
                return;
            };
            try
            {
                for each (_local_2 in _arg_1.ul)
                {
                    if (((!(_local_2 == null)) && (String(_local_2.userName).toLowerCase() == String(this.objData.strUsername).toLowerCase())))
                    {
                        this.objData.guildRank = int(_local_2.Rank);
                        return;
                    };
                };
            }
            catch(e:Error)
            {
            };
        }

        public function updateGuildInfo():void
        {
            if (this.rootClass.ui.mcPopup.currentLabel == "GuildPanelNew")
            {
                if (this.rootClass.getChildByName("guildPanel"))
                {
                    ((this.rootClass.getChildByName("guildPanel") as MovieClip).getChildAt(0) as MovieClip).updateData();
                };
            };
        }

        public function initInventory(arrItems:Array):void
        {
            var i:* = undefined;
            var costumeSlots:Array;
            var cs:String;
            var wearES:Object;
            trace(("[Avatar] initInventory: " + this.pnm));
            if (arrItems == null)
            {
                this.items = [];
            }
            else
            {
                this.items = arrItems;
                i = 0;
                while (i < this.items.length)
                {
                    if (this.items[i] == null)
                    {
                        this.items.splice(i, 1);
                        i--;
                    }
                    else
                    {
                        this.items[i].iQty = int(this.items[i].iQty);
                        this.rootClass.world.invTree[this.items[i].ItemID] = this.items[i];
                    };
                    i++;
                };
                if (((!(this.objData == null)) && (!(this.objData.eqp == null))))
                {
                    costumeSlots = ["Weapon", "he", "ba", "co"];
                    for each (cs in costumeSlots)
                    {
                        try
                        {
                            if (this.objData.eqp[cs] != null) continue;
                            wearES = this.getWearAtES(cs);
                            if (wearES == null) continue;
                            this.objData.eqp[cs] = {};
                            this.objData.eqp[cs].sFile = wearES.sFile;
                            this.objData.eqp[cs].sLink = wearES.sLink;
                            this.objData.eqp[cs].sType = wearES.sType;
                            this.loadMovieAtES(cs, wearES.sFile, wearES.sLink);
                        }
                        catch(e:Error)
                        {
                            trace(((("[Avatar] ERR initInventory costume load: " + cs) + " ") + e.message));
                            if (isMyAvatar)
                            {
                                markEquipmentLoaded(cs);
                            };
                        };
                    };
                };
            };
        }

        public function cleanInventory():void
        {
            var _local_2:*;
            var _local_1:* = 0;
            while (_local_1 < this.items.length)
            {
                _local_2 = this.items[_local_1];
                if (_local_2.iQty == null)
                {
                    _local_2.iQty = 1;
                };
                _local_1++;
            };
        }

        public function initBank(_arg_1:Array):void
        {
            var _local_2:int;
            if (_arg_1 == null)
            {
                this.bank = [];
            }
            else
            {
                this.bank = _arg_1;
                _local_2 = 0;
                while (_local_2 < this.bank.length)
                {
                    if (this.bank[_local_2].bCoins == 0)
                    {
                        this.iBankCount++;
                    };
                    this.bank[_local_2].iQty = int(this.bank[_local_2].iQty);
                    _local_2++;
                };
            };
        }

        public function bankFromInv(_arg_1:int):void
        {
            var _local_2:int;
            while (_local_2 < this.items.length)
            {
                if (this.items[_local_2].ItemID == _arg_1)
                {
                    if (this.items[_local_2].bCoins == 0)
                    {
                        this.iBankCount++;
                    };
                    this.rootClass.world.addItemsToBank(this.rootClass.copyObj(this.items.splice(_local_2, 1)));
                    this.rootClass.world.invTree[_arg_1].iQty = 0;
                    this.removeFromFiltered(_arg_1);
                    this.rootClass.world.bankinfo.bankFromInv(_arg_1);
                    return;
                };
                _local_2++;
            };
            _local_2 = 0;
            while (_local_2 < this.houseitems.length)
            {
                if (this.houseitems[_local_2].ItemID == _arg_1)
                {
                    if (this.houseitems[_local_2].bCoins == 0)
                    {
                        this.iBankCount++;
                    };
                    this.rootClass.world.addItemsToBank(this.rootClass.copyObj(this.houseitems.splice(_local_2, 1)));
                    this.rootClass.world.invTree[_arg_1].iQty = 0;
                    this.removeFromFiltered(_arg_1);
                    this.rootClass.world.bankinfo.bankFromInv(_arg_1);
                    return;
                };
                _local_2++;
            };
        }

        public function bankToInv(_arg_1:int):void
        {
            var _local_2:Object = this.rootClass.world.bankinfo.bankToInv(_arg_1);
            if (_local_2 == null)
            {
                return;
            };
            var _local_3:Boolean = ((_local_2.bHouse != null) ? (int(_local_2.bHouse) == 1) : false);
            (((((_local_3) || (_local_2.sType == "House")) || (_local_2.sType == "Floor Item")) || (_local_2.sType == "Wall Item")) ? this.houseitems : this.items).push(_local_2);
            this.rootClass.world.invTree[_arg_1] = _local_2;
        }

        public function bankSwapInv(_arg_1:int, _arg_2:int):void
        {
            var _local_3:Object;
            var _local_4:Object;
            var _local_6:Boolean;
            var _local_5:int;
            _local_5 = 0;
            while (_local_5 < this.items.length)
            {
                if (this.items[_local_5].ItemID == _arg_1)
                {
                    _local_4 = this.items.splice(_local_5, 1)[0];
                    break;
                };
                _local_5++;
            };
            _local_5 = 0;
            while (_local_5 < this.houseitems.length)
            {
                if (this.houseitems[_local_5].ItemID == _arg_1)
                {
                    _local_4 = this.houseitems.splice(_local_5, 1)[0];
                    break;
                };
                _local_5++;
            };
            _local_3 = this.rootClass.world.bankinfo.bankToInv(_arg_2);
            if (((!(_local_3 == null)) && (!(_local_4 == null))))
            {
                this.rootClass.world.bankinfo.addItem(this.rootClass.copyObj(_local_4));
                if (_local_4.bCoins == 0)
                {
                    this.iBankCount++;
                };
                this.rootClass.world.invTree[_arg_1].iQty = 0;
                _local_6 = ((_local_3.bHouse != null) ? (int(_local_3.bHouse) == 1) : false);
                (((((_local_6) || (_local_3.sType == "House")) || (_local_3.sType == "Floor Item")) || (_local_3.sType == "Wall Item")) ? this.houseitems : this.items).push(_local_3);
                if (_local_3.bCoins == 0)
                {
                    this.iBankCount--;
                };
                this.rootClass.world.invTree[_arg_2] = _local_3;
                this.rootClass.world.bankinfo.bankFromInv(_arg_1);
            };
        }

        public function removeItem(_arg_1:Object):void
        {
            var _local_4:int;
            var _local_5:int;
            if (((((_arg_1.hasOwnProperty("bBank")) && (Boolean(_arg_1.bBank))) && (!(InvCat.isClass(_arg_1)))) && (!(InvCat.isClass(this.getItemByID(_arg_1.ItemID))))))
            {
                if (!(int(_arg_1.ItemID) > 0))
                {
                    _arg_1.ItemID = this.rootClass.world.bankinfo.idByCharItemID(int(_arg_1.CharItemID));
                };
                if (!(int(_arg_1.ItemID) > 0))
                {
                    return;
                };
                if (this.isItemInInventory(_arg_1.ItemID))
                {
                    this.bankFromInv(_arg_1.ItemID);
                };
                this.removeFromBank(_arg_1);
                return;
            };
            if (!_arg_1.hasOwnProperty("iQty"))
            {
                _arg_1.iQty = 1;
            };
            var _local_2:int;
            while (_local_2 < this.items.length)
            {
                if (this.items[_local_2].CharItemID == _arg_1.CharItemID)
                {
                    _local_4 = ((_arg_1.hasOwnProperty("iQtyNow")) ? _arg_1.iQtyNow : (this.items[_local_2].iQty - _arg_1.iQty));
                    if (((this.items[_local_2].sES == "ar") || (_local_4 < 1)))
                    {
                        this.items[_local_2].iQty = 0;
                        this.rootClass.resetInvTreeByItemID(this.items[_local_2].ItemID);
                        this.removeFromFiltered(this.items[_local_2].ItemID);
                        this.items.splice(_local_2, 1);
                    }
                    else
                    {
                        this.items[_local_2].iQty = _local_4;
                    };
                    return;
                };
                _local_2++;
            };
            var _local_3:int;
            while (_local_3 < this.houseitems.length)
            {
                _local_5 = ((_arg_1.hasOwnProperty("iQtyNow")) ? _arg_1.iQtyNow : (this.houseitems[_local_3].iQty - _arg_1.iQty));
                if (this.houseitems[_local_3].CharItemID == _arg_1.CharItemID)
                {
                    if (_local_5 > 0)
                    {
                        this.houseitems[_local_3].iQty = _local_5;
                    }
                    else
                    {
                        this.houseitems[_local_3].iQty = 0;
                        this.removeFromFiltered(this.houseitems[_local_3].ItemID);
                        this.houseitems.splice(_local_3, 1);
                    };
                    return;
                };
                _local_3++;
            };
        }

        public function removeItemByID(_arg_1:int, _arg_2:int=1):void
        {
            var _local_3:int;
            while (_local_3 < this.items.length)
            {
                if (this.items[_local_3].ItemID == _arg_1)
                {
                    if (((this.items[_local_3].sES == "ar") || (this.items[_local_3].iQty <= _arg_2)))
                    {
                        this.items[_local_3].iQty = 0;
                        this.items.splice(_local_3, 1);
                    }
                    else
                    {
                        this.items[_local_3].iQty = (this.items[_local_3].iQty - _arg_2);
                    };
                    return;
                };
                _local_3++;
            };
            _local_3 = 0;
            while (_local_3 < this.houseitems.length)
            {
                if (this.houseitems[_local_3].ItemID == _arg_1)
                {
                    if (this.houseitems[_local_3].iQty <= _arg_2)
                    {
                        this.houseitems[_local_3].iQty = 0;
                        this.houseitems.splice(_local_3, 1);
                    }
                    else
                    {
                        this.houseitems[_local_3].iQty = (this.houseitems[_local_3].iQty - _arg_2);
                    };
                    return;
                };
                _local_3++;
            };
        }

        public function removeFromFiltered(_arg_1:int):void
        {
            if (!this.filtered_list)
            {
                return;
            };
            if (((this.filtered_list) && (this.filtered_list.length < 1)))
            {
                return;
            };
            var _local_2:int;
            while (_local_2 < this.filtered_list.length)
            {
                if (this.filtered_list[_local_2].ItemID == _arg_1)
                {
                    this.filtered_list.splice(_local_2, 1);
                    return;
                };
                _local_2++;
            };
        }

        public function get filtered_inventory():Array
        {
            return (((this.filtered_list) && (this.filtered_list.length > 0)) ? this.filtered_list : (((this.rootClass.ui.mcPopup.currentLabel == "HouseInventory") || (this.rootClass.ui.mcPopup.currentLabel == "HouseBank")) ? this.houseitems : this.items));
        }

        public function addItem(_arg_1:Object):void
        {
            var _local_2:Array;
            if ((((Boolean(_arg_1.bBank)) && (!(InvCat.isClass(_arg_1)))) && (!(InvCat.isClass(this.getItemByID(_arg_1.ItemID))))))
            {
                if (this.isItemInInventory(_arg_1.ItemID))
                {
                    this.bankFromInv(_arg_1.ItemID);
                };
                this.addToBank(_arg_1);
                return;
            };
            var _local_3:Boolean = ((_arg_1.bHouse != null) ? (int(_arg_1.bHouse) == 1) : false);
            _local_2 = (((((_local_3) || (_arg_1.sType == "House")) || (_arg_1.sType == "Floor Item")) || (_arg_1.sType == "Wall Item")) ? this.houseitems : this.items);
            var _local_4:int;
            while (_local_4 < _local_2.length)
            {
                if (_local_2[_local_4].ItemID == _arg_1.ItemID)
                {
                    if (_arg_1.hasOwnProperty("iQtyNow"))
                    {
                        _local_2[_local_4].iQty = int(_arg_1.iQtyNow);
                    }
                    else
                    {
                        _local_2[_local_4].iQty = (_local_2[_local_4].iQty + int(_arg_1.iQty));
                    };
                    return;
                };
                _local_4++;
            };
            _arg_1.iQty = int(_arg_1.iQty);
            delete _arg_1.iQtyNow;
            this.rootClass.world.invTree[_arg_1.ItemID] = _arg_1;
            _local_2.push(_arg_1);
        }

        public function addToBank(_arg_1:*):void
        {
            var _local_2:* = ((_arg_1.hasOwnProperty("iQtyNow")) ? _arg_1.iQtyNow : null);
            if (this.rootClass.world.bankinfo.adjustQty(int(_arg_1.ItemID), _local_2, int(_arg_1.iQty)) != -1)
            {
                return;
            };
            if (!this.rootClass.world.bankinfo.loadedFor(String(_arg_1.sType)))
            {
                return;
            };
            var _local_3:Object = this.rootClass.copyObj(_arg_1);
            _local_3.iQty = ((_local_2 != null) ? int(_local_2) : int(_arg_1.iQty));
            delete _local_3.iQtyNow;
            if (_local_3.iQty < 1)
            {
                return;
            };
            _local_3.bBank = 1;
            this.rootClass.world.bankinfo.addItemsToBank([_local_3]);
            if (int(_local_3.bCoins) == 0)
            {
                this.iBankCount++;
            };
        }

        public function removeFromBank(_arg_1:*):void
        {
            var _local_2:int = ((_arg_1.hasOwnProperty("iQty")) ? int(_arg_1.iQty) : 1);
            var _local_3:int = this.rootClass.world.bankinfo.adjustQty(int(_arg_1.ItemID), ((_arg_1.hasOwnProperty("iQtyNow")) ? _arg_1.iQtyNow : null), -(_local_2));
            if (_local_3 != 0)
            {
                return;
            };
            this.rootClass.resetInvTreeByItemID(int(_arg_1.ItemID));
            this.removeFromFiltered(int(_arg_1.ItemID));
        }

        public function varVal(_arg_1:String):*
        {
            var _local_2:* = MovieClip(this.pMC.mcChar.stage.getChildAt(0));
            var _local_3:* = _local_2.world;
            return (_local_2.sfc.getRoom(_local_3.curRoom).getUser(this.uid).getVariable(_arg_1));
        }

        public function getItemByCharID(_arg_1:Number):Object
        {
            var _local_2:int;
            var _local_3:int;
            var _local_4:int;
            if (this.items != null)
            {
                _local_2 = 0;
                while (_local_2 < this.items.length)
                {
                    if (this.items[_local_2].CharItemID == _arg_1)
                    {
                        return (this.items[_local_2]);
                    };
                    _local_2++;
                };
            };
            if (this.houseitems != null)
            {
                _local_3 = 0;
                while (_local_3 < this.houseitems.length)
                {
                    if (this.houseitems[_local_3].CharItemID == _arg_1)
                    {
                        return (this.houseitems[_local_3]);
                    };
                    _local_3++;
                };
            };
            if (this.bank != null)
            {
                _local_4 = 0;
                while (_local_4 < this.bank.length)
                {
                    if (this.bank[_local_4].CharItemID == _arg_1)
                    {
                        return (this.bank[_local_4]);
                    };
                    _local_4++;
                };
            };
            return (null);
        }

        public function getItemByID(_arg_1:int):Object
        {
            var _local_2:int;
            var _local_3:int;
            var _local_4:int;
            if (this.items != null)
            {
                _local_2 = 0;
                while (_local_2 < this.items.length)
                {
                    if (this.items[_local_2].ItemID == _arg_1)
                    {
                        return (this.items[_local_2]);
                    };
                    _local_2++;
                };
            };
            if (this.houseitems != null)
            {
                _local_3 = 0;
                while (_local_3 < this.houseitems.length)
                {
                    if (this.houseitems[_local_3].ItemID == _arg_1)
                    {
                        return (this.houseitems[_local_3]);
                    };
                    _local_3++;
                };
            };
            if (this.tempitems != null)
            {
                _local_4 = 0;
                while (_local_4 < this.tempitems.length)
                {
                    if (this.tempitems[_local_4].ItemID == _arg_1)
                    {
                        return (this.tempitems[_local_4]);
                    };
                    _local_4++;
                };
            };
            if (this.rootClass.world.bankinfo != null)
            {
                if (this.rootClass.world.bankinfo.isItemInBank(_arg_1))
                {
                    return (this.rootClass.world.bankinfo.getBankItem(_arg_1));
                };
            };
            return (null);
        }

        public function getItemIDByName(_arg_1:String):int
        {
            var _local_2:int;
            var _local_3:int;
            var _local_4:int;
            if (this.items != null)
            {
                _local_2 = 0;
                while (_local_2 < this.items.length)
                {
                    if (this.items[_local_2].sName == _arg_1)
                    {
                        return (this.items[_local_2].ItemID);
                    };
                    _local_2++;
                };
            };
            if (this.houseitems != null)
            {
                _local_3 = 0;
                while (_local_3 < this.houseitems.length)
                {
                    if (this.houseitems[_local_3].sName == _arg_1)
                    {
                        return (this.houseitems[_local_3].ItemID);
                    };
                    _local_3++;
                };
            };
            if (this.tempitems != null)
            {
                _local_4 = 0;
                while (_local_4 < this.tempitems.length)
                {
                    if (this.tempitems[_local_4].sName == _arg_1)
                    {
                        return (this.tempitems[_local_4].ItemID);
                    };
                    _local_4++;
                };
            };
            return (-1);
        }

        public function isItemInBank(_arg_1:Number):Boolean
        {
            var _local_2:int;
            if (this.bank != null)
            {
                _local_2 = 0;
                while (_local_2 < this.bank.length)
                {
                    if (this.bank[_local_2].ItemID == _arg_1)
                    {
                        return (true);
                    };
                    _local_2++;
                };
            };
            return (false);
        }

        public function isItemInInventory(_arg_1:Object):Boolean
        {
            var _local_3:int;
            var _local_4:int;
            var _local_2:int = ((isNaN(Number(_arg_1))) ? this.getItemIDByName(String(_arg_1)) : int(_arg_1));
            if (_local_2 > 0)
            {
                if (this.items != null)
                {
                    _local_3 = 0;
                    while (_local_3 < this.items.length)
                    {
                        if (this.items[_local_3].ItemID == _local_2)
                        {
                            return (true);
                        };
                        _local_3++;
                    };
                };
                if (this.houseitems != null)
                {
                    _local_4 = 0;
                    while (_local_4 < this.houseitems.length)
                    {
                        if (this.houseitems[_local_4].ItemID == _local_2)
                        {
                            return (true);
                        };
                        _local_4++;
                    };
                };
            };
            return (false);
        }

        public function isItemStackMaxed(_arg_1:Number):Boolean
        {
            var _local_2:int;
            if (this.bank != null)
            {
                _local_2 = 0;
                while (_local_2 < this.bank.length)
                {
                    if (((this.bank[_local_2].ItemID == _arg_1) && (this.bank[_local_2].iQty >= this.bank[_local_2].iStk)))
                    {
                        return (true);
                    };
                    _local_2++;
                };
            };
            if (this.items != null)
            {
                _local_2 = 0;
                while (_local_2 < this.items.length)
                {
                    if (((this.items[_local_2].ItemID == _arg_1) && (this.items[_local_2].iQty >= this.items[_local_2].iStk)))
                    {
                        return (true);
                    };
                    _local_2++;
                };
            };
            if (this.houseitems != null)
            {
                _local_2 = 0;
                while (_local_2 < this.houseitems.length)
                {
                    if (((this.houseitems[_local_2].ItemID == _arg_1) && (this.houseitems[_local_2].iQty >= this.houseitems[_local_2].iStk)))
                    {
                        return (true);
                    };
                    _local_2++;
                };
            };
            return (false);
        }

        public function addTempItem(_arg_1:Object):void
        {
            var _local_2:int;
            while (_local_2 < this.tempitems.length)
            {
                if (this.tempitems[_local_2].ItemID == _arg_1.ItemID)
                {
                    this.tempitems[_local_2].iQty = (this.tempitems[_local_2].iQty + int(_arg_1.iQty));
                    return;
                };
                _local_2++;
            };
            this.tempitems.push(_arg_1);
            this.rootClass.world.invTree[_arg_1.ItemID] = _arg_1;
        }

        public function removeTempItem(_arg_1:int, _arg_2:int):void
        {
            var _local_3:int;
            while (_local_3 < this.tempitems.length)
            {
                if (this.tempitems[_local_3].ItemID == _arg_1)
                {
                    if (this.tempitems[_local_3].iQty > _arg_2)
                    {
                        this.tempitems[_local_3].iQty = (this.tempitems[_local_3].iQty - _arg_2);
                    }
                    else
                    {
                        this.tempitems[_local_3].iQty = 0;
                        this.tempitems.splice(_local_3, 1);
                    };
                    return;
                };
                _local_3++;
            };
        }

        public function checkTempItem(_arg_1:int, _arg_2:int):Boolean
        {
            var _local_3:int;
            while (_local_3 < this.tempitems.length)
            {
                if (((this.tempitems[_local_3].ItemID == _arg_1) && (this.tempitems[_local_3].iQty >= _arg_2)))
                {
                    return (true);
                };
                _local_3++;
            };
            return (false);
        }

        public function getTempItemQty(_arg_1:int):int
        {
            var _local_2:int;
            while (_local_2 < this.tempitems.length)
            {
                if (this.tempitems[_local_2].ItemID == _arg_1)
                {
                    return (this.tempitems[_local_2].iQty);
                };
                _local_2++;
            };
            return (-1);
        }

        public function unequipItemAtES(_arg_1:String):void
        {
            var _local_2:int;
            if (this.items != null)
            {
                _local_2 = 0;
                while (_local_2 < this.items.length)
                {
                    if (this.items[_local_2].sES == _arg_1)
                    {
                        this.items[_local_2].bEquip = 0;
                        this.removeItemAnimation(this.items[_local_2].sMeta);
                    };
                    _local_2++;
                };
            };
            if (this.tempitems != null)
            {
                _local_2 = 0;
                while (_local_2 < this.tempitems.length)
                {
                    if (this.tempitems[_local_2].sES == _arg_1)
                    {
                        this.tempitems[_local_2].bEquip = 0;
                    };
                    _local_2++;
                };
            };
        }

        public function unequipItemAtType(_arg_1:String):void
        {
            var _local_2:int;
            if (this.items != null)
            {
                _local_2 = 0;
                while (_local_2 < this.items.length)
                {
                    if (this.items[_local_2].sType == _arg_1)
                    {
                        this.items[_local_2].bEquip = 0;
                        this.removeItemAnimation(this.items[_local_2].sMeta);
                    };
                    _local_2++;
                };
            };
            if (this.tempitems != null)
            {
                _local_2 = 0;
                while (_local_2 < this.tempitems.length)
                {
                    if (this.tempitems[_local_2].sType == _arg_1)
                    {
                        this.tempitems[_local_2].bEquip = 0;
                    };
                    _local_2++;
                };
            };
        }

        public function getWearAtES(_arg_1:String):Object
        {
            var _local_2:int;
            if (((!(this.items == null)) && (this.items.length > 0)))
            {
                _local_2 = 0;
                while (_local_2 < this.items.length)
                {
                    if (((this.items[_local_2].bWear == 1) && (this.items[_local_2].sES == _arg_1)))
                    {
                        return (this.items[_local_2]);
                    };
                    _local_2++;
                };
            };
            return (null);
        }

        public function unwearItemAtES(_arg_1:String):void
        {
            var _local_2:int;
            if (this.items == null)
            {
                return;
            };
            _local_2 = 0;
            while (_local_2 < this.items.length)
            {
                if (this.items[_local_2].sES == _arg_1)
                {
                    this.items[_local_2].bWear = 0;
                };
                _local_2++;
            };
        }

        public function wearItem(_arg_1:int):void
        {
            var _local_2:int;
            if (((!(this.items == null)) && (this.items.length > 0)))
            {
                _local_2 = 0;
                while (_local_2 < this.items.length)
                {
                    if (this.items[_local_2].ItemID == _arg_1)
                    {
                        this.unwearItemAtES(this.items[_local_2].sES);
                        this.items[_local_2].bWear = 1;
                        return;
                    };
                    _local_2++;
                };
            };
        }

        public function unwearItem(_arg_1:int):void
        {
            var _local_2:int;
            if (((!(this.items == null)) && (this.items.length > 0)))
            {
                _local_2 = 0;
                while (_local_2 < this.items.length)
                {
                    if (this.items[_local_2].ItemID == _arg_1)
                    {
                        this.items[_local_2].bWear = 0;
                        return;
                    };
                    _local_2++;
                };
            };
        }

        public function equipItem(_arg_1:int):void
        {
            var _local_2:int;
            this.rootClass.world.afkPostpone();
            if (((!(this.items == null)) && (this.items.length > 0)))
            {
                _local_2 = 0;
                while (_local_2 < this.items.length)
                {
                    if (this.items[_local_2].ItemID == _arg_1)
                    {
                        if (this.items[_local_2].sType == "Item")
                        {
                            this.unequipItemAtType(this.items[_local_2].sType);
                        }
                        else
                        {
                            this.unequipItemAtES(this.items[_local_2].sES);
                        };
                        this.items[_local_2].bEquip = 1;
                        this.updateItemAnimation(this.items[_local_2].sMeta);
                        return;
                    };
                    _local_2++;
                };
            };
            if (((!(this.tempitems == null)) && (this.tempitems.length > 0)))
            {
                _local_2 = 0;
                while (_local_2 < this.tempitems.length)
                {
                    if (this.tempitems[_local_2].ItemID == _arg_1)
                    {
                        if (this.tempitems[_local_2].sType == "Item")
                        {
                            this.unequipItemAtType(this.tempitems[_local_2].sType);
                        }
                        else
                        {
                            this.unequipItemAtES(this.tempitems[_local_2].sES);
                        };
                        this.tempitems[_local_2].bEquip = 1;
                        return;
                    };
                    _local_2++;
                };
            };
        }

        public function unequipItem(_arg_1:int):void
        {
            var _local_2:int;
            if (((!(this.items == null)) && (this.items.length > 0)))
            {
                _local_2 = 0;
                while (_local_2 < this.items.length)
                {
                    if (this.items[_local_2].ItemID == _arg_1)
                    {
                        this.items[_local_2].bEquip = 0;
                        this.removeItemAnimation(this.items[_local_2].sMeta);
                        return;
                    };
                    _local_2++;
                };
            };
            if (((!(this.tempitems == null)) && (this.tempitems.length > 0)))
            {
                _local_2 = 0;
                while (_local_2 < this.tempitems.length)
                {
                    if (this.tempitems[_local_2].ItemID == _arg_1)
                    {
                        this.tempitems[_local_2].bEquip = 0;
                        return;
                    };
                    _local_2++;
                };
            };
        }

        public function calculateIntoBoosts():void
        {
            var _local_1:*;
            var _local_2:*;
            var _local_3:*;
            var _local_4:*;
            var _local_5:*;
            this.boosts = {
                "dmgall":[0, ""],
                "undead":[0, ""],
                "human":[0, ""],
                "chaos":[0, ""],
                "dragonkin":[0, ""],
                "orc":[0, ""],
                "drakath":[0, ""],
                "elemental":[0, ""],
                "cp":[0, ""],
                "gold":[0, ""],
                "rep":[0, ""],
                "exp":[0, ""]
            };
            for (_local_1 in this.objData.eqp)
            {
                if (_local_1 != "ar")
                {
                    if (this.objData.eqp[_local_1].sMeta != null)
                    {
                        _local_2 = this.objData.eqp[_local_1].sMeta.split(",");
                        if (_local_2.length >= 1)
                        {
                            _local_3 = 0;
                            while (_local_3 < _local_2.length)
                            {
                                _local_4 = _local_2[_local_3].split(":")[0].toLowerCase();
                                _local_5 = _local_2[_local_3].split(":")[1];
                                if (this.boosts.hasOwnProperty(_local_4))
                                {
                                    if (_local_5 > this.boosts[_local_4][0])
                                    {
                                        this.boosts[_local_4] = [_local_5, _local_1];
                                    };
                                };
                                _local_3++;
                            };
                        };
                    };
                };
            };
            if (this.rootClass.ui.getChildByName("mcStatsPanel"))
            {
                this.rootClass.ui.getChildByName("mcStatsPanel").updateBoosts();
                return;
            };
        }

        public function checkItemAnimation():void
        {
            var _local_1:uint;
            while (_local_1 < this.items.length)
            {
                if (this.items[_local_1].bEquip == 1)
                {
                    this.updateItemAnimation(this.items[_local_1].sMeta);
                };
                _local_1++;
            };
        }

        private function updateItemAnimation(_arg_1:String):void
        {
            var _local_5:Array;
            if (_arg_1 == null)
            {
                return;
            };
            if (((_arg_1.indexOf("anim") < 0) && (_arg_1.indexOf("proj") < 0)))
            {
                return;
            };
            var _local_2:* = "";
            var _local_3:Number = -1;
            var _local_4:Array = _arg_1.split(",");
            var _local_6:uint;
            while (_local_6 < _local_4.length)
            {
                _local_5 = _local_4[_local_6].split(":");
                if (_local_5[0] == "anim")
                {
                    _local_2 = _local_5[1];
                }
                else
                {
                    if (_local_5[0] == "chance")
                    {
                        _local_3 = Number(_local_5[1]);
                    };
                    if (_local_5[0] == "proj")
                    {
                        this.strProj = _local_5[1];
                    };
                };
                _local_6++;
            };
            if (((!(_local_2 == "")) && (_local_3 > 0)))
            {
                this.specialAnimation[_local_2] = _local_3;
            };
        }

        private function removeItemAnimation(_arg_1:String):*
        {
            var _local_2:String;
            if (_arg_1 == null)
            {
                return;
            };
            if (_arg_1.indexOf("proj") > -1)
            {
                this.strProj = "";
            };
            for (_local_2 in this.specialAnimation)
            {
                if (_arg_1.indexOf(_local_2) > -1)
                {
                    delete this.specialAnimation[_local_2];
                    return;
                };
            };
        }

        public function isItemEquipped(_arg_1:int):Boolean
        {
            var _local_2:* = this.getItemByID(_arg_1);
            if ((((_local_2 == null) || (_local_2.bEquip == null)) || (_local_2.bEquip == 0)))
            {
                return (false);
            };
            return (true);
        }

        public function getClassArmor(_arg_1:String):Object
        {
            if (this.items == null)
            {
                return (null);
            };
            var _local_2:int;
            while (_local_2 < this.items.length)
            {
                if ((((this.items[_local_2].bEquip == 1) && (this.items[_local_2].sName == _arg_1)) && (this.items[_local_2].sES == "ar")))
                {
                    return (this.items[_local_2]);
                };
                _local_2++;
            };
            return (null);
        }

        public function getEquippedItemBySlot(_arg_1:String):Object
        {
            if (this.items == null)
            {
                return (null);
            };
            var _local_2:int;
            while (_local_2 < this.items.length)
            {
                if (((this.items[_local_2].bEquip == 1) && (this.items[_local_2].sES == _arg_1)))
                {
                    return (this.items[_local_2]);
                };
                _local_2++;
            };
            return (null);
        }

        public function getItemByEquipSlot(_arg_1:String):Object
        {
            if ((((!(this.objData == null)) && (!(this.objData.eqp == null))) && (!(this.objData.eqp[_arg_1] == null))))
            {
                return (this.objData.eqp[_arg_1]);
            };
            return (null);
        }

        public function updateArmorRep():void
        {
            var _local_1:* = this.getEquippedItemBySlot("ar");
            if (_local_1 != null)
            {
                _local_1.iQty = Number(this.objData.iCP);
            };
        }

        public function getArmorRep(_arg_1:String=""):int
        {
            if (_arg_1 == "")
            {
                _arg_1 = this.objData.strClassName;
            };
            var _local_2:* = this.getEquippedItemBySlot("ar");
            if (_local_2 != null)
            {
                return (_local_2.iQty);
            };
            return (0);
        }

        public function getCPByID(_arg_1:int):int
        {
            var _local_2:* = this.getItemByID(_arg_1);
            if (_local_2 != null)
            {
                return (_local_2.iQty);
            };
            return (-1);
        }

        public function updateRep():void
        {
            var _local_1:* = this.objData.iRank;
            var _local_2:* = this.objData.iCP;
            var _local_3:int = this.rootClass.getRankFromPoints(_local_2);
            var _local_4:int;
            var _local_5:* = this.rootClass.world;
            if (_local_3 < this.rootClass.iRankMax)
            {
                _local_4 = (this.rootClass.arrRanks[_local_3] - this.rootClass.arrRanks[(_local_3 - 1)]);
            };
            this.objData.iCurCP = (_local_2 - this.rootClass.arrRanks[(_local_3 - 1)]);
            this.objData.iRank = _local_3;
            this.objData.iCPToRank = _local_4;
            if (((this.isMyAvatar) && (!(_local_1 == _local_3))))
            {
                _local_5.updatePortrait(this);
            };
            if (this.isMyAvatar)
            {
                this.rootClass.updateRepBar();
            };
        }

        public function levelUp():void
        {
            this.healAnimation();
            var _local_1:* = this.pMC.addChild(new LevelUpDisplay());
            _local_1.t.ti.text = this.objData.intLevel;
            _local_1.x = this.pMC.mcChar.x;
            _local_1.y = (this.pMC.pname.y + 10);
            this.rootClass.FB_showFeedDialog("Level Up!", (("reached Level " + this.objData.intLevel) + " in AQWorlds!"), "aqw-levelup.jpg");
        }

        public function rankUp(_arg_1:String, _arg_2:int):void
        {
            this.healAnimation();
            var _local_3:* = this.pMC.addChild(new RankUpDisplay());
            _local_3.t.ti.text = ((_arg_1 + ", Rank ") + _arg_2);
            _local_3.x = this.pMC.mcChar.x;
            _local_3.y = (this.pMC.pname.y + 10);
        }

        public function healAnimation():void
        {
            this.rootClass.mixer.playSound("Heal");
            var _local_1:* = this.pMC.parent.addChild(new sp_eh1());
            _local_1.x = this.pMC.x;
            _local_1.y = this.pMC.y;
        }

        public function isUpgraded():Boolean
        {
            return ((!(this.objData == null)) && (int(this.objData.iUpgDays) >= 0));
        }

        public function hasUpgraded():Boolean
        {
            return (int(this.objData.iUpg) > 0);
        }

        public function isVerified():Boolean
        {
            return (((this.objData.intAQ > 0) || (this.objData.intDF > 0)) || (this.objData.intMQ > 0));
        }

        public function isStaff():Boolean
        {
            return (Number(this.objData.bStaff) == 1);
        }

        public function hasStaffPermission(permission:String):Boolean
        {
            if (this.objData == null || this.objData.staffPermissions == null)
            {
                return false;
            };

            var permissions:Object = this.objData.staffPermissions;
            var key:String = permission.toLowerCase();
            if (Number(permissions["*"]) == 1 || Number(permissions[key]) == 1)
            {
                return true;
            };

            var dot:int = key.lastIndexOf(".");
            while (dot > 0)
            {
                if (Number(permissions[key.substring(0, dot) + ".*"]) == 1)
                {
                    return true;
                };
                dot = key.lastIndexOf(".", dot - 1);
            };
            return false;
        }

        public function isEmailVerified():Boolean
        {
            return (this.objData.intActivationFlag == 5);
        }

        public function updatePending(_arg_1:int):void
        {
            var _local_5:String;
            var _local_6:uint;
            if (this.objData.pending == null)
            {
                _local_5 = "";
                _local_6 = 0;
                while (_local_6 < 500)
                {
                    _local_5 = (_local_5 + String.fromCharCode(0));
                    _local_6++;
                };
                this.objData.pending = _local_5;
            };
            var _local_2:int = Math.floor((_arg_1 >> 3));
            var _local_3:int = (_arg_1 % 8);
            var _local_4:int = this.objData.pending.charCodeAt(_local_2);
            _local_4 = (_local_4 | (1 << _local_3));
            this.objData.pending = ((this.objData.pending.substr(0, _local_2) + String.fromCharCode(_local_4)) + this.objData.pending.substr((_local_2 + 1)));
        }

        public function updateScrolls(_arg_1:int):void
        {
            var _local_5:String;
            var _local_6:uint;
            if (this.objData.scrolls == null)
            {
                _local_5 = "";
                _local_6 = 0;
                while (_local_6 < 500)
                {
                    _local_5 = (_local_5 + String.fromCharCode(0));
                    _local_6++;
                };
                this.objData.scrolls = _local_5;
            };
            var _local_2:int = Math.floor((_arg_1 >> 3));
            var _local_3:int = (_arg_1 % 8);
            var _local_4:int = this.objData.scrolls.charCodeAt(_local_2);
            _local_4 = (_local_4 | (1 << _local_3));
            this.objData.scrolls = ((this.objData.scrolls.substr(0, _local_2) + String.fromCharCode(_local_4)) + this.objData.scrolls.substr((_local_2 + 1)));
        }

        public function handleItemAnimation():void
        {
            var _local_2:String;
            var _local_3:Class;
            var _local_4:MovieClip;
            var _local_1:Number = (Math.random() * 100);
            for (_local_2 in this.specialAnimation)
            {
                if (_local_1 < this.specialAnimation[_local_2])
                {
                    _local_3 = (this.rootClass.world.getClass(_local_2) as Class);
                    if (_local_3 != null)
                    {
                        _local_4 = (new (_local_3)() as MovieClip);
                        _local_4.x = this.pMC.x;
                        _local_4.y = this.pMC.y;
                        if (this.pMC.mcChar.scaleX < 0)
                        {
                            _local_4.scaleX = (_local_4.scaleX * -1);
                        };
                        try
                        {
                            _local_4.fxDeadline = (getTimer() + 20000);
                        }
                        catch(eDl:Error)
                        {
                        };
                        this.rootClass.world.CHARS.addChild(_local_4);
                    };
                    return;
                };
            };
        }

        public function get FirstLoad():Boolean
        {
            return (this.firstLoad);
        }

        public function get LoadCount():int
        {
            return (this.getPendingEquipmentCount());
        }

        public function registerPendingEquipment(_arg_1:String):void
        {
            if (this.pendingEquipment[_arg_1] == null)
            {
                this.pendingEquipment[_arg_1] = true;
                trace(((("[Avatar] registerPendingEquipment: " + _arg_1) + " total ") + this.getPendingEquipmentCount()));
            };
        }

        public function markAnyEquipmentLoaded():void
        {
            var _local_1:String;
            for (_local_1 in this.pendingEquipment)
            {
                delete this.pendingEquipment[_local_1];
                trace(((("[Avatar] ERR markAnyEquipmentLoaded: recovered slot " + _local_1) + " remaining ") + this.getPendingEquipmentCount()));
                break;
            };
            if (((this.isMyAvatar) && (this.firstLoad)))
            {
                this.checkLoadComplete();
            };
        }

        public function markEquipmentLoaded(_arg_1:String):void
        {
            if (this.pendingEquipment[_arg_1] != null)
            {
                delete this.pendingEquipment[_arg_1];
                trace(((("[Avatar] markEquipmentLoaded: " + _arg_1) + " remaining ") + this.getPendingEquipmentCount()));
            };
            if (((this.isMyAvatar) && (this.firstLoad)))
            {
                this.checkLoadComplete();
            };
        }

        private function getPendingEquipmentCount():int
        {
            var _local_2:String;
            var _local_1:int;
            for (_local_2 in this.pendingEquipment)
            {
                _local_1++;
            };
            return (_local_1);
        }

        private function isEquipmentLoadComplete():Boolean
        {
            return (this.getPendingEquipmentCount() == 0);
        }

        public function checkLoadComplete():void
        {
            trace(((((((((("[Avatar] checkLoadComplete: init " + this.isInitializingEquipment) + " pending ") + this.getPendingEquipmentCount()) + " invLoaded ") + this.invLoaded) + " firstLoad ") + this.firstLoad) + " pMC ") + (!(this.pMC == null))));
            if (this.isInitializingEquipment)
            {
                return;
            };
            if (((((this.isEquipmentLoadComplete()) && (this.invLoaded)) && (this.firstLoad)) && (!(this.pMC == null))))
            {
                trace("[Avatar] checkLoadComplete: character load complete");
                this.pMC.gotoAndPlay("in1");
                this.pMC.isLoaded = true;
                this.pMC.handleAfterAvatarLoad();
                this.firstDone();
                try
                {
                    this.rootClass.world.rootClass.mailStart();
                }
                catch(e:Error)
                {
                };
                this.rootClass.world.rootClass.showTracking("7");
                this.rootClass.world.rootClass.chatF.pushMsg("server", "Character load complete.", "SERVER", "", 0);
                this.rootClass.updateXPBar();
                this.rootClass.updateRepBar();
                if (((!(this.objData == null)) && (!(this.objData.intGold == null))))
                {
                    this.rootClass.setGoldDisplay(this.objData.intGold);
                };
            };
        }

        public function firstDone():void
        {
            this.firstLoad = false;
        }

        public function get iBankCount():int
        {
            return (this.rootClass.world.bankinfo.Count);
        }

        public function set iBankCount(_arg_1:int):void
        {
            this.rootClass.world.bankinfo.Count = _arg_1;
        }


    }
}//package 

