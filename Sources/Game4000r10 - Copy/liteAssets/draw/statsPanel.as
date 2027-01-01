// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.statsPanel

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.text.TextFormat;
    import flash.display.*;
    import flash.events.*;
    import flash.net.*;

    public class statsPanel extends MovieClip 
    {

        public var bContainer:MovieClip;
        public var mcStatzPanel:MovieClip;
        public var bg:MovieClip;
        public var btnExit:MovieClip;
        public var btnHelp:MovieClip;
        public var btnHelp2:MovieClip;
        public var btnHelp3:MovieClip;
        public var tCat:TextField;
        public var tCombat1:TextField;
        public var tCombat2:TextField;
        public var tCore:TextField;
        public var tMod:TextField;
        public var tName:TextField;
        public var tStats:TextField;
        private var r:MovieClip;
        private var world:MovieClip;
        internal var tt:MovieClip;
        private var allocated:Object;
        private var nextMode:String;
        private var uoLeaf:Object;
        private var uoData:Object;
        private var stp:Object;
        private var stg:Object;
        internal var tStatVals:Array = ["STR", "INT", "DEX", "END", "WIS", "LCK"];
        internal var tStatFormats:Array = [];
        internal var tFormats:Array = [];
        internal var tValues:Array = ["$cai", "$cao", "$cpi", "$cpo", "$cmi", "$cmo", "$chi", "$cho", "$cdi", "$cdo", "$cmc"];
        internal var tCombatFormats1:Array = [];
        internal var tCombatFormats2:Array = [];
        internal var tCombat1Vals:Array = ["$ap", "$sp", "$thi", "$tha"];
        internal var tCombat2Vals:Array = ["$tcr", "$scm", "$tdo"];
        internal var boostsObj:Object = {};

        // Custom stat point allocator embedded inside sprite 2092.
        private var statPointPanel:MovieClip;
        private var savedStatAllocation:Object = {};
        private var pendingStatAllocation:Object = {};
        private var availableStatPoints:int = 0;
        private var hasStatPointData:Boolean = false;
        private var statKeys:Array = ["STR", "INT", "DEX", "END", "WIS", "LCK"];
        private var statPlusButtons:Array = [
            "mcStrPlus", "mcIntPlus", "mcDexPlus",
            "mcEndPlus", "mcWisPlus", "mcLuckPlus"
        ];
        private var statMinusButtons:Array = [
            "mcStrMinus", "mcIntMinus", "mcDexMinus",
            "mcEndMinus", "mcWisMinus", "mcLuckMinus"
        ];
        private var statTextFields:Object = {
            "STR":"strStrength",
            "INT":"strIntellect",
            "DEX":"strDexterity",
            "END":"strEndurance",
            "WIS":"strWisdom",
            "LCK":"strLuck"
        };

        public function statsPanel(_arg_1:MovieClip)
        {
            this.r = _arg_1;
            this.world = this.r.world;
            this.uoLeaf = this.world.myLeaf();
            this.uoData = this.world.myAvatar.objData;
            this.stp = new Object();
            this.stg = new Object();
            this.addEventListener(Event.ADDED_TO_STAGE, this.onStage, false, 0, true);
            this.addEventListener(MouseEvent.MOUSE_DOWN, this.onDrag, false, 0, true);
            this.addEventListener(MouseEvent.MOUSE_UP, this.onStop, false, 0, true);
            this.btnHelp.addEventListener(MouseEvent.CLICK, this.onHelp, false, 0, true);
            this.btnHelp2.addEventListener(MouseEvent.CLICK, this.onHelp, false, 0, true);
            this.btnHelp3.addEventListener(MouseEvent.CLICK, this.onHelp, false, 0, true);
            this.btnExit.addEventListener(MouseEvent.CLICK, this.onExit, false, 0, true);
            this.tName.mouseEnabled = false;
            this.tCat.mouseEnabled = false;

            this.statPointPanel = this.mcStatzPanel;
            this.bindStatPointControls();
            this.refreshStatPointPanel();

            this.updateBoosts();
        }

        public function onHelp(_arg_1:MouseEvent):void
        {
            navigateToURL(new URLRequest("https://www.aq.com/lore/guides/stats"), "_blank");
        }

        public function cleanup():void
        {
            var _local_1:MovieClip;
            if (parent != null)
            {
                _local_1 = MovieClip(parent);
                _local_1.removeChild(this);
                this.r.stage.focus = null;
            };
        }

        public function onExit(_arg_1:MouseEvent):void
        {
            this.cleanup();
        }

        public function onStage(_arg_1:Event):void
        {
            this.updateBase();
            this.update();
            this.removeEventListener(Event.ADDED_TO_STAGE, this.onStage);
            this.tt = new ToolTipMC(this.r);
            addChild(this.tt);
        }

        private function getCatDefinition():String
        {
            switch (this.uoData.sClassCat)
            {
                case "M1":
                    return ("Tank Melee");
                case "M2":
                    return ("Dodge Melee");
                case "M3":
                    return ("Full Hybrid");
                case "M4":
                    return ("Power Melee");
                case "C1":
                    return ("Offensive Caster");
                case "C2":
                    return ("Defensive Caster");
                case "C3":
                    return ("Power Caster");
                case "S1":
                    return ("Luck Hybrid");
                default:
                    return ("Adventurer");
            };
        }

        private function buildStu():void
        {
            var _local_5:String;
            var _local_6:String;
            var _local_1:Object = this.r.getCategoryStats(this.uoData.sClassCat, this.uoLeaf.intLevel);
            var _local_2:* = "";
            var _local_3:int;
            _local_3 = 0;
            while (_local_3 < this.r.stats.length)
            {
                _local_2 = this.r.stats[_local_3];
                this.stg[("^" + _local_2)] = 0;
                this.stp[("_" + _local_2)] = Math.floor(_local_1[_local_2]);
                _local_3++;
            };
            var _local_4:* = this.world.uoTree[this.r.sfc.myUserName.toLowerCase()];
            for (_local_5 in _local_4.tempSta)
            {
                if (_local_5 != "innate")
                {
                    for (_local_6 in _local_4.tempSta[_local_5])
                    {
                        if (this.stg[("^" + _local_6)] == null)
                        {
                            this.stg[("^" + _local_6)] = 0;
                        };
                        this.stg[("^" + _local_6)] = (this.stg[("^" + _local_6)] + int(_local_4.tempSta[_local_5][_local_6]));
                    };
                };
            };
        }

        private function fixValues(_arg_1:String, _arg_2:Number):Array
        {
            var _local_3:Array = [((((_arg_1 == "$chi") || (_arg_1 == "$cmc")) || (_arg_1 == "$tha")) ? this.r.coeffToPct(_arg_2) : this.r.coeffToPct((_arg_2 - 1)))];
            switch (_arg_1)
            {
                case "$cai":
                    _local_3[0] = (_local_3[0] * -1);
                    return ((_arg_2 <= 0.2) ? [this.r.coeffToPct((1 - 0.2)), "*"] : _local_3);
                case "$cao":
                    return ((_arg_2 <= 0.1) ? [this.r.coeffToPct((0.1 - 1)), "*"] : _local_3);
                case "$tha":
                    return ((_arg_2 >= 0.5) ? [this.r.coeffToPct((1 - 0.5)), "*"] : _local_3);
                case "$cpi":
                    _local_3[0] = (_local_3[0] * -1);
                    return ((_arg_2 <= 0.2) ? [this.r.coeffToPct((1 - 0.2)), "*"] : _local_3);
                case "$cmi":
                    _local_3[0] = (_local_3[0] * -1);
                    return ((_arg_2 <= 0.2) ? [this.r.coeffToPct((1 - 0.2)), "*"] : _local_3);
                case "$cmo":
                    return ((_arg_2 <= 0.2) ? [this.r.coeffToPct((1 - 0.1)), "*"] : _local_3);
                case "$cdi":
                    _local_3[0] = (_local_3[0] * -1);
                    return (_local_3);
            };
            return (_local_3);
        }

        private function determineColor(_arg_1:String, _arg_2:Number):*
        {
            if (!this.allocated[_arg_1])
            {
                this.allocated[_arg_1] = _arg_2;
                return (0xCCCCCC);
            };
            var _local_3:Number = (this.fixValues(_arg_1, _arg_2)[0] - 1);
            var _local_4:Number = (this.fixValues(_arg_1, this.allocated[_arg_1])[0] - 1);
            if (_arg_1 == "$cmc")
            {
                _local_3 = (_local_3 * -1);
                _local_4 = (_local_4 * -1);
            };
            if (_local_3 < _local_4)
            {
                return (0x666666);
            };
            if (_local_3 > _local_4)
            {
                return (0xCC9900);
            };
            return (0xCCCCCC);
        }

        private function determineStatColor(_arg_1:String, _arg_2:Number):*
        {
            var _local_3:Number = (this.stp[("_" + _arg_1)] + this.stg[("^" + _arg_1)]);
            var _local_4:Number = _arg_2;
            if (_local_3 > _local_4)
            {
                return (0x666666);
            };
            if (_local_3 < _local_4)
            {
                return (0xCC9900);
            };
            return (0xCCCCCC);
        }

        private function allocateBaseValues():void
        {
            var _local_2:*;
            var _local_3:*;
            if (!this.allocated)
            {
                this.allocated = new Object();
            };
            if (this.r.baseClassStats)
            {
                for (_local_3 in this.r.baseClassStats)
                {
                    this.allocated[_local_3] = this.r.baseClassStats[_local_3];
                };
                this.allocated["intHPMax"] = this.uoLeaf.intHPMax;
                this.r.baseClassStats = null;
                return;
            };
            var _local_1:* = this.world.uoTree[this.r.sfc.myUserName.toLowerCase()].sta;
            for each (_local_2 in this.tValues)
            {
                this.allocated[_local_2] = _local_1[_local_2];
            };
            for each (_local_2 in this.tCombat1Vals)
            {
                this.allocated[_local_2] = _local_1[_local_2];
            };
            for each (_local_2 in this.tCombat2Vals)
            {
                this.allocated[_local_2] = _local_1[_local_2];
            };
            this.allocated["intHPMax"] = this.uoLeaf.intHPMax;
        }

        public function updateBase():void
        {
            this.tName.text = this.uoData.strClassName;
            this.tCat.text = this.getCatDefinition();
            this.allocateBaseValues();
        }

        public function update():void
        {
            var _local_5:String;
            var _local_6:int;
            var _local_8:*;
            var _local_9:*;
            var _local_10:*;
            var _local_11:*;
            var _local_12:*;
            var _local_13:Array;
            var _local_14:*;
            var _local_15:*;
            var _local_16:TextFormat;
            var _local_17:int;
            // Pull the latest saved allocation before building the Core Stats display.
            this.refreshStatPointPanel();
            this.buildStu();
            var _local_1:* = this.world.uoTree[this.r.sfc.myUserName.toLowerCase()].sta;
            var _local_2:int = Math.floor((100 - this.world.myAvatar.getEquippedItemBySlot("Weapon").iRng));
            var _local_3:int = (100 + this.world.myAvatar.getEquippedItemBySlot("Weapon").iRng);
            var _local_4:Object = this.getEnhances();
            this.tCore.text = ((((((((((((((((((_local_2 + "% - ") + _local_3) + "%\n") + _local_4["Weapon"][0]) + _local_4["Weapon"][1]) + ((_local_4["Weapon"][2] != "") ? (", " + _local_4["Weapon"][2]) : "")) + "\n") + _local_4["ar"][0]) + _local_4["ar"][1]) + "\n") + _local_4["ba"][0]) + _local_4["ba"][1]) + ((_local_4["ba"][2] != "") ? (", " + _local_4["ba"][2]) : "")) + "\n") + _local_4["he"][0]) + _local_4["he"][1]) + ((_local_4["he"][2] != "") ? (", " + _local_4["he"][2]) : "")) + "\n");
            var _local_7:int;
            this.tStats.text = "";
            for each (_local_8 in this.tStatVals)
            {
                _local_17 = (this.savedStatAllocation[_local_8] != null)
                    ? int(this.savedStatAllocation[_local_8])
                    : 0;
                this.tStats.appendText(((((this.stp[("_" + _local_8)] + this.stg[("^" + _local_8)] + _local_17) + " (") + ((_local_1[("$" + _local_8)]) ? _local_1[("$" + _local_8)] : 0)) + ")\n"));
                this.tStatFormats[_local_7] = [(this.tStats.text.lastIndexOf("(") + 1), this.tStats.text.lastIndexOf(")"), this.determineStatColor(_local_8, _local_1[("$" + _local_8)])];
                _local_7++;
            };
            this.tCombat1.text = "";
            _local_7 = 0;
            for each (_local_9 in this.tCombat1Vals)
            {
                if (((_local_9 == "$ap") || (_local_9 == "$sp")))
                {
                    _local_5 = String(_local_1[_local_9]);
                };
                if (_local_9 == "$thi")
                {
                    _local_5 = (this.r.coeffToPct(Number(((1 - this.r.baseMiss) + _local_1["$thi"]))) + "%");
                };
                if (_local_9 == "$tha")
                {
                    _local_13 = this.fixValues("$tha", _local_1["$tha"]);
                    _local_5 = ((((_local_13.length == 2) ? _local_13[1] : "") + _local_13[0]) + "%");
                };
                _local_6 = this.tCombat1.length;
                this.tCombat1.appendText((_local_5 + "\n"));
                this.tCombatFormats1[_local_7] = [_local_6, this.tCombat1.length, this.determineColor(_local_9, _local_1[_local_9])];
                _local_7++;
            };
            this.tCombat2.text = "";
            _local_7 = 0;
            for each (_local_10 in this.tCombat2Vals)
            {
                _local_6 = this.tCombat2.length;
                this.tCombat2.appendText((this.r.coeffToPct(_local_1[_local_10]) + "%\n"));
                this.tCombatFormats2[_local_7] = [_local_6, this.tCombat2.length, this.determineColor(_local_10, _local_1[_local_10])];
                _local_7++;
            };
            _local_6 = this.tCombat2.length;
            this.tCombat2.appendText(String(this.uoLeaf.intHPMax));
            this.tCombatFormats2[_local_7] = [_local_6, this.tCombat2.length, this.determineColor("intHPMax", this.uoLeaf.intHPMax)];
            this.tMod.text = "";
            _local_7 = 0;
            for each (_local_11 in this.tValues)
            {
                _local_14 = ((this.stg[("^" + _local_11)] != null) ? (_local_1[_local_11] + this.stg[("^" + _local_11)]) : _local_1[_local_11]);
                _local_15 = this.fixValues(_local_11, _local_14);
                _local_6 = this.tMod.length;
                this.tMod.appendText((((_local_15.length == 2) ? (_local_15[1] + _local_15[0]) : _local_15[0]) + "%\n"));
                this.tFormats[_local_7] = [_local_6, this.tMod.length, this.determineColor(_local_11, _local_14)];
                _local_7++;
            };
            for each (_local_12 in this.tStatFormats)
            {
                _local_16 = this.tStats.getTextFormat(_local_12[0], _local_12[1]);
                _local_16.color = _local_12[2];
                _local_16.leading = 4;
                this.tStats.setTextFormat(_local_16, _local_12[0], _local_12[1]);
            };
            for each (_local_12 in this.tFormats)
            {
                _local_16 = this.tMod.getTextFormat(_local_12[0], _local_12[1]);
                _local_16.color = _local_12[2];
                _local_16.leading = 2.6;
                this.tMod.setTextFormat(_local_16, _local_12[0], _local_12[1]);
            };
            for each (_local_12 in this.tCombatFormats1)
            {
                _local_16 = this.tCombat1.getTextFormat(_local_12[0], _local_12[1]);
                _local_16.color = _local_12[2];
                _local_16.leading = 2;
                this.tCombat1.setTextFormat(_local_16, _local_12[0], _local_12[1]);
            };
            for each (_local_12 in this.tCombatFormats2)
            {
                _local_16 = this.tCombat2.getTextFormat(_local_12[0], _local_12[1]);
                _local_16.color = _local_12[2];
                _local_16.leading = 2;
                this.tCombat2.setTextFormat(_local_16, _local_12[0], _local_12[1]);
            };
            this.tCore.height = (this.tCore.textHeight + 4);
            this.tStats.height = (this.tStats.textHeight + 4);
            this.tCombat1.height = (this.tCombat1.textHeight + 4);
            this.tCombat2.height = (this.tCombat2.textHeight + 4);
            this.tMod.height = (this.tMod.textHeight + 4);

        }

        private function findStatControl(instanceName:String):DisplayObject
        {
            if (this.statPointPanel == null)
            {
                return null;
            }

            return this.findStatControlIn(this.statPointPanel, instanceName);
        }

        private function findStatControlIn(container:DisplayObjectContainer, instanceName:String):DisplayObject
        {
            var i:int;
            var child:DisplayObject;
            var found:DisplayObject;

            for (i = 0; i < container.numChildren; i++)
            {
                child = container.getChildAt(i);
                if (child.name == instanceName)
                {
                    return child;
                }

                if (child is DisplayObjectContainer)
                {
                    found = this.findStatControlIn(DisplayObjectContainer(child), instanceName);
                    if (found != null)
                    {
                        return found;
                    }
                }
            }

            return null;
        }

        private function bindStatPointControls():void
        {
            var i:int;
            var target:InteractiveObject;

            if (this.statPointPanel == null)
            {
                trace("[StatPoints] mcStatzPanel was not found inside statsPanel (sprite 2092).");
                return;
            }

            for (i = 0; i < this.statPlusButtons.length; i++)
            {
                target = this.findStatControl(String(this.statPlusButtons[i])) as InteractiveObject;
                if (target != null)
                {
                    target.addEventListener(MouseEvent.CLICK, this.onStatPlusClick, false, 0, true);
                }
                else
                {
                    trace("[StatPoints] Missing plus button: " + this.statPlusButtons[i]);
                }
            }

            for (i = 0; i < this.statMinusButtons.length; i++)
            {
                target = this.findStatControl(String(this.statMinusButtons[i])) as InteractiveObject;
                if (target != null)
                {
                    target.addEventListener(MouseEvent.CLICK, this.onStatMinusClick, false, 0, true);
                }
                else
                {
                    trace("[StatPoints] Missing minus button: " + this.statMinusButtons[i]);
                }
            }

            target = this.findStatControl("mcSaveStats") as InteractiveObject;
            if (target != null)
            {
                target.addEventListener(MouseEvent.CLICK, this.onSaveStatPointsClick, false, 0, true);
            }
            else
            {
                trace("[StatPoints] Missing save button: mcSaveStats");
            }

            target = this.findStatControl("mcResetStats") as InteractiveObject;
            if (target != null)
            {
                target.addEventListener(MouseEvent.CLICK, this.onResetStatPointsClick, false, 0, true);
            }
            else
            {
                trace("[StatPoints] Missing reset button: mcResetStats");
            }
        }

        private function getStatKeyFromButton(buttonName:String):String
        {
            if (buttonName.indexOf("mcStr") == 0) return "STR";
            if (buttonName.indexOf("mcInt") == 0) return "INT";
            if (buttonName.indexOf("mcDex") == 0) return "DEX";
            if (buttonName.indexOf("mcEnd") == 0) return "END";
            if (buttonName.indexOf("mcWis") == 0) return "WIS";
            if (buttonName.indexOf("mcLuck") == 0) return "LCK";
            return "";
        }

        private function onStatPlusClick(event:MouseEvent):void
        {
            var target:DisplayObject = event.currentTarget as DisplayObject;
            if (target != null)
            {
                this.adjustStatPoint(this.getStatKeyFromButton(target.name), 1);
            }
        }

        private function onStatMinusClick(event:MouseEvent):void
        {
            var target:DisplayObject = event.currentTarget as DisplayObject;
            if (target != null)
            {
                this.adjustStatPoint(this.getStatKeyFromButton(target.name), -1);
            }
        }

        private function adjustStatPoint(key:String, amount:int):void
        {
            if (!this.hasStatPointData || key == "")
            {
                return;
            }

            var nextValue:int = int(this.pendingStatAllocation[key]) + amount;
            if (nextValue < 0 || nextValue > 999)
            {
                return;
            }

            if (amount > 0 && this.getRemainingStatPoints() <= 0)
            {
                return;
            }

            this.pendingStatAllocation[key] = nextValue;
            this.renderStatPointPanel();
        }

        private function onResetStatPointsClick(event:MouseEvent):void
        {
            if (!this.hasStatPointData)
            {
                return;
            }

            // Reset all six allocations to zero. The refunded points remain
            // pending until the player presses Save.
            this.pendingStatAllocation = this.normalizeStatAllocation(null);
            this.renderStatPointPanel();
        }

        private function onSaveStatPointsClick(event:MouseEvent):void
        {
            if (!this.hasStatPointData || this.r == null || this.r.sfc == null || !this.r.sfc.isConnected)
            {
                return;
            }

            if (this.getRemainingStatPoints() < 0 || this.statAllocationsMatch(this.savedStatAllocation, this.pendingStatAllocation))
            {
                return;
            }

            // The emulator validates available points and the server-side stat caps.
            this.r.sfc.sendXtMessage(
                "zm",
                "saveStatPoints",
                [
                    String(this.pendingStatAllocation["STR"]),
                    String(this.pendingStatAllocation["INT"]),
                    String(this.pendingStatAllocation["DEX"]),
                    String(this.pendingStatAllocation["END"]),
                    String(this.pendingStatAllocation["WIS"]),
                    String(this.pendingStatAllocation["LCK"])
                ],
                "str",
                1
            );
        }

        private function normalizeStatAllocation(source:Object):Object
        {
            var result:Object = {};
            var key:String;
            var value:int;

            for each (key in this.statKeys)
            {
                value = 0;
                if (source != null && source.hasOwnProperty(key))
                {
                    value = int(source[key]);
                }

                if (value < 0) value = 0;
                if (value > 999) value = 999;
                result[key] = value;
            }

            return result;
        }

        private function copyStatAllocation(source:Object):Object
        {
            var result:Object = {};
            var key:String;

            for each (key in this.statKeys)
            {
                result[key] = int(source[key]);
            }

            return result;
        }

        private function getStatAllocationTotal(allocation:Object):int
        {
            var total:int = 0;
            var key:String;

            for each (key in this.statKeys)
            {
                total += int(allocation[key]);
            }

            return total;
        }

        private function getRemainingStatPoints():int
        {
            return this.availableStatPoints
                + this.getStatAllocationTotal(this.savedStatAllocation)
                - this.getStatAllocationTotal(this.pendingStatAllocation);
        }

        private function statAllocationsMatch(first:Object, second:Object):Boolean
        {
            var key:String;

            for each (key in this.statKeys)
            {
                if (int(first[key]) != int(second[key]))
                {
                    return false;
                }
            }

            return true;
        }

        private function refreshStatPointPanel():void
        {
            if (this.statPointPanel == null)
            {
                return;
            }

            var leaf:Object = this.world.uoTree[this.r.sfc.myUserName.toLowerCase()];
            if (leaf != null && leaf.statPoints != null && leaf.statAllocation != null)
            {
                var incoming:Object = this.normalizeStatAllocation(leaf.statAllocation);
                var hasPendingChanges:Boolean = this.hasStatPointData
                    && !this.statAllocationsMatch(this.savedStatAllocation, this.pendingStatAllocation);
                var confirmsPending:Boolean = hasPendingChanges
                    && this.statAllocationsMatch(incoming, this.pendingStatAllocation);

                this.availableStatPoints = Math.max(0, int(leaf.statPoints));
                this.savedStatAllocation = incoming;

                // Preserve unsubmitted clicks during gear/aura stat refreshes.
                // A matching server allocation confirms a successful Save.
                if (!hasPendingChanges || confirmsPending)
                {
                    this.pendingStatAllocation = this.copyStatAllocation(this.savedStatAllocation);
                }

                this.hasStatPointData = true;
            }

            this.renderStatPointPanel();
        }

        private function renderStatPointPanel():void
        {
            if (this.statPointPanel == null)
            {
                return;
            }

            var points:int = this.hasStatPointData ? this.getRemainingStatPoints() : 0;
            var pointsField:TextField = this.findStatControl("strStatPoints") as TextField;
            if (pointsField != null)
            {
                pointsField.text = String(points);
            }
            else
            {
                trace("[StatPoints] Missing text field: strStatPoints");
            }

            var key:String;
            var field:TextField;
            for each (key in this.statKeys)
            {
                field = this.findStatControl(String(this.statTextFields[key])) as TextField;
                if (field != null)
                {
                    field.text = String(this.pendingStatAllocation[key] == null ? 0 : this.pendingStatAllocation[key]);
                }
                else
                {
                    trace("[StatPoints] Missing stat text field: " + this.statTextFields[key]);
                }
            }
        }

        private function getProc(_arg_1:Object):String
        {
            var _local_2:* = "";
            if (((_arg_1) && (_arg_1.hasOwnProperty("ProcID"))))
            {
                switch (_arg_1.ProcID)
                {
                    case 2:
                        _local_2 = "Spiral Carve";
                        break;
                    case 3:
                        _local_2 = "Awe Blast";
                        break;
                    case 4:
                        _local_2 = "Health Vamp";
                        break;
                    case 5:
                        _local_2 = "Mana Vamp";
                        break;
                    case 6:
                        _local_2 = "Powerword DIE";
                        break;
                    case 7:
                        _local_2 = "Lacerate";
                        break;
                    case 8:
                        _local_2 = "Smite";
                        break;
                    case 9:
                        _local_2 = "Valiance";
                        break;
                    case 10:
                        _local_2 = "Arcana's Concerto";
                        break;
                    case 11:
                        _local_2 = "Acheron";
                        break;
                    case 12:
                        _local_2 = "Elysium";
                        break;
                    case 13:
                        _local_2 = "Praxis";
                        break;
                    case 14:
                        _local_2 = "Dauntless";
                        break;
                    case 15:
                        _local_2 = "Ravenous";
                        break;
                    default:
                        _local_2 = "None";
                };
            };
            return (_local_2);
        }

        private function getEnh(_arg_1:String):Array
        {
            var _local_4:*;
            var _local_2:Array = ["None", "", ""];
            var _local_3:Object = this.world.myAvatar.getEquippedItemBySlot(_arg_1);
            _local_2[2] = this.getProc(_local_3);
            if (!_local_3)
            {
                return (_local_2);
            };
            if (_local_3.PatternID != null)
            {
                _local_4 = this.r.world.enhPatternTree[_local_3.PatternID];
            };
            if (_local_3.EnhPatternID != null)
            {
                _local_4 = this.r.world.enhPatternTree[_local_3.EnhPatternID];
            };
            if (!_local_4)
            {
                return (_local_2);
            };
            _local_2[0] = _local_4.sName;
            _local_2[1] = ((_local_3.EnhRty > 1) ? (" +" + String((_local_3.EnhRty - 1))) : "");
            if (_local_4.hasOwnProperty("DIS"))
            {
                _local_2[0] = this.r.getDisplayEnhName(_local_4);
                _local_2[2] = this.r.getDisplayEnhTraitName(_local_4);
            };
            return (_local_2);
        }

        private function getEnhances():Object
        {
            var _local_2:*;
            var _local_1:Object = {
                "Weapon":[],
                "ar":[],
                "ba":[],
                "he":[]
            };
            this.r.world.initPatternTree();
            for (_local_2 in _local_1)
            {
                _local_1[_local_2] = this.getEnh(_local_2);
            };
            return (_local_1);
        }

        private function handleMissing(_arg_1:String):String
        {
            return ((_arg_1 == "NaN") ? "100" : _arg_1);
        }

        private function onDrag(_arg_1:MouseEvent):void
        {
            this.startDrag();
        }

        private function onStop(_arg_1:MouseEvent):void
        {
            this.stopDrag();
        }

        public function updateBoosts():void
        {
            var _local_3:*;
            var _local_4:MovieClip;
            var _local_5:*;
            var _local_6:int;
            var _local_7:String;
            var _local_8:String;
            var _local_9:MovieClip;
            var _local_10:MovieClip;
            var _local_11:MovieClip;
            var _local_12:MovieClip;
            var _local_13:*;
            while (this.bContainer.numChildren > 1)
            {
                this.bContainer.removeChildAt(1);
            };
            var _local_1:Object = this.r.world.myAvatar.boosts;
            var _local_2:Boolean;
            for each (_local_3 in _local_1)
            {
                if (_local_3[0] > 0)
                {
                    _local_2 = true;
                    break;
                };
            };
            this.bContainer.visible = _local_2;
            if (!_local_2)
            {
                return;
            };
            this.boostsObj = {};
            this.boostsObj["dmgBoost"] = "";
            for (_local_3 in _local_1)
            {
                _local_7 = _local_1[_local_3][0];
                if (Number(_local_7) != 0)
                {
                    _local_8 = Math.round(((Number(_local_7) - 1) * 100)).toString();
                    switch (_local_3)
                    {
                        case "dmgall":
                            this.boostsObj["dmgBoost"] = (this.boostsObj["dmgBoost"] + (("All +" + _local_8) + "%\n"));
                            break;
                        case "undead":
                            this.boostsObj["dmgBoost"] = (this.boostsObj["dmgBoost"] + (("Undead +" + _local_8) + "%\n"));
                            break;
                        case "human":
                            this.boostsObj["dmgBoost"] = (this.boostsObj["dmgBoost"] + (("Human +" + _local_8) + "%\n"));
                            break;
                        case "chaos":
                            this.boostsObj["dmgBoost"] = (this.boostsObj["dmgBoost"] + (("Chaos +" + _local_8) + "%\n"));
                            break;
                        case "dragonkin":
                            this.boostsObj["dmgBoost"] = (this.boostsObj["dmgBoost"] + (("Dragonkin +" + _local_8) + "%\n"));
                            break;
                        case "orc":
                            this.boostsObj["dmgBoost"] = (this.boostsObj["dmgBoost"] + (("Orc +" + _local_8) + "%\n"));
                            break;
                        case "drakath":
                            this.boostsObj["dmgBoost"] = (this.boostsObj["dmgBoost"] + (("Drakath +" + _local_8) + "%\n"));
                            break;
                        case "elemental":
                            this.boostsObj["dmgBoost"] = (this.boostsObj["dmgBoost"] + (("Elemental +" + _local_8) + "%\n"));
                            break;
                        case "cp":
                            this.boostsObj["classBoost"] = (("Class Points +" + _local_8) + "%");
                            break;
                        case "gold":
                            this.boostsObj["goldBoost"] = (("Gold +" + _local_8) + "%");
                            break;
                        case "rep":
                            this.boostsObj["repBoost"] = (("Reputation +" + _local_8) + "%");
                            break;
                        case "exp":
                            this.boostsObj["xpBoost"] = (("Experience +" + _local_8) + "%");
                            break;
                    };
                };
            };
            _local_4 = new damageBoost();
            for (_local_5 in this.boostsObj)
            {
                switch (_local_5)
                {
                    case "dmgBoost":
                        if (this.boostsObj[_local_5] == "") break;
                        this.bContainer.addChild(_local_4);
                        _local_4.scaleX = 0.043;
                        _local_4.scaleY = 0.04;
                        _local_4.name = "dmgBoost";
                        _local_4.addEventListener(MouseEvent.MOUSE_OVER, this.onBoostGet, false, 0, true);
                        _local_4.addEventListener(MouseEvent.MOUSE_OUT, this.onBoostOut, false, 0, true);
                        break;
                    case "classBoost":
                        _local_9 = new classBoost();
                        this.bContainer.addChild(_local_9);
                        _local_9.scaleX = 0.043;
                        _local_9.scaleY = 0.04;
                        _local_9.name = "classBoost";
                        _local_9.addEventListener(MouseEvent.MOUSE_OVER, this.onBoostGet, false, 0, true);
                        _local_9.addEventListener(MouseEvent.MOUSE_OUT, this.onBoostOut, false, 0, true);
                        break;
                    case "goldBoost":
                        _local_10 = new goldBoost();
                        this.bContainer.addChild(_local_10);
                        _local_10.scaleX = 0.043;
                        _local_10.scaleY = 0.04;
                        _local_10.name = "goldBoost";
                        _local_10.addEventListener(MouseEvent.MOUSE_OVER, this.onBoostGet, false, 0, true);
                        _local_10.addEventListener(MouseEvent.MOUSE_OUT, this.onBoostOut, false, 0, true);
                        break;
                    case "repBoost":
                        _local_11 = new repBoost();
                        this.bContainer.addChild(_local_11);
                        _local_11.scaleX = 0.043;
                        _local_11.scaleY = 0.04;
                        _local_11.name = "repBoost";
                        _local_11.addEventListener(MouseEvent.MOUSE_OVER, this.onBoostGet, false, 0, true);
                        _local_11.addEventListener(MouseEvent.MOUSE_OUT, this.onBoostOut, false, 0, true);
                        break;
                    case "xpBoost":
                        _local_12 = new xpBoost();
                        this.bContainer.addChild(_local_12);
                        _local_12.scaleX = 0.043;
                        _local_12.scaleY = 0.04;
                        _local_12.name = "xpBoost";
                        _local_12.addEventListener(MouseEvent.MOUSE_OVER, this.onBoostGet, false, 0, true);
                        _local_12.addEventListener(MouseEvent.MOUSE_OUT, this.onBoostOut, false, 0, true);
                        break;
                };
            };
            _local_6 = 1;
            while (_local_6 < this.bContainer.numChildren)
            {
                _local_13 = this.bContainer.getChildAt(_local_6);
                if ((_local_13 is MovieClip))
                {
                    _local_13.y = 3;
                    _local_13.x = (((_local_6 - 1) * _local_13.width) + 2);
                };
                _local_6++;
            };
        }

        private function onBoostGet(_arg_1:MouseEvent):void
        {
            var _local_2:String = _arg_1.currentTarget.name;
            this.tt.openWith({
                "str":this.boostsObj[_local_2],
                "fromlocal":{
                    "x":(this.bContainer.x + (this.bContainer.width / 2)),
                    "y":(this.bContainer.y + this.bContainer.height)
                }
            });
        }

        private function onBoostOut(_arg_1:MouseEvent):void
        {
            this.tt.close();
        }


    }
}//package liteAssets.draw

