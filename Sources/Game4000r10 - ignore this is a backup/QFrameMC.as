// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//QFrameMC

package 
{
    import flash.display.MovieClip;
    import flash.filters.GlowFilter;
    import liteAssets.mobile.TouchScroll;
    import liteAssets.mobile.TurnInStepper;
    import flash.events.MouseEvent;
    import flash.display.DisplayObject;
    import flash.geom.Rectangle;
    import liteAssets.draw.detailedCheck;
    import flash.text.TextFormat;
    import flash.events.Event;
    import flash.display.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import flash.net.*;
    import liteAssets.draw.*;
    import flash.filters.*;

    public class QFrameMC extends MovieClip 
    {

        private static const CHOICE_GLOW:GlowFilter = new GlowFilter(16763955, 1, 5, 5, 2, 1, true, false);

        public var cnt:MovieClip;
        public var world:MovieClip;
        public var rootClass:MovieClip;
        public var qData:Object = null;
        internal var qMode:String = null;
        internal var choiceID:int = -1;
        internal var isOpen:Boolean = false;
        internal var mc:MovieClip;
        internal var mDown:Boolean = false;
        internal var hRun:int = 0;
        internal var dRun:int = 0;
        internal var mbY:int = 0;
        internal var mhY:int = 0;
        internal var mbD:int = 0;
        internal var qTouch:TouchScroll;
        internal var qStep:TurnInStepper;
        internal var qly:int = 70;
        internal var qdy:int = 58;
        internal var qla:Array = [];
        internal var qlb:Array = [];
        public var qIDs:Array = [];
        public var sIDs:Array = [];
        public var tIDs:Array = [];
        internal var rewardCount:int = -1;

        public function QFrameMC():void
        {
            addFrameScript(6, this.frame7, 11, this.frame12, 15, this.frame16);
            this.mc = MovieClip(this);
            this.mc.x = 0;
            this.mc.y = 65;
            this.mc.cnt.bg.btnClose.addEventListener(MouseEvent.CLICK, this.xClick);
            this.mc.cnt.bg.btnTry.visible = false;
            this.mc.cnt.bg.btnPin.visible = false;
            this.mc.cnt.bg.btnWiki.visible = false;
        }

        public function onPin(_arg_1:MouseEvent):void
        {
            var _local_2:*;
            this.rootClass.pinnedQuests = "";
            if (!_arg_1.shiftKey)
            {
                for each (_local_2 in this.qIDs)
                {
                    this.rootClass.pinnedQuests = (this.rootClass.pinnedQuests + (_local_2 + ","));
                };
            };
        }

        public function open():*
        {
            this.rootClass = MovieClip(this.stage.getChildAt(0));
            this.mc.cnt.bg.btnPin.addEventListener(MouseEvent.CLICK, this.onPin, false, 0, true);
            this.mc.cnt.bg.btnWiki.addEventListener(MouseEvent.CLICK, this.onWiki, false, 0, true);
            this.world = this.rootClass.world;
            this.mc = MovieClip(this);
            this.mc.cnt.bg.fx.visible = false;
            if (this.rootClass.isDialoqueUp())
            {
                this.mc.cnt.bg.fx.visible = true;
            };
            if (!this.isOpen)
            {
                this.isOpen = true;
                this.mc.cnt.gotoAndPlay("intro");
            }
            else
            {
                this.isOpen = false;
                this.fClose();
            };
        }

        public function onWiki(_arg_1:MouseEvent):void
        {
            if (!this.qData)
            {
                return;
            };
            navigateToURL(new URLRequest(("http://aqwwiki.wikidot.com/search:site/a/p/q/" + this.qData.sName)), "_blank");
        }

        public function showQuestList():*
        {
            var _local_1:int;
            var _local_2:int;
            this.killStepper();
            TouchTargets.pad(this.mc.cnt.bg.btnClose);
            this.mc.cnt.bg.btnPin.visible = this.rootClass.litePreference.data.bQuestPin;
            this.mc.cnt.bg.btnWiki.visible = false;
            if ((((this.qMode == "l") && (!(this.world.getActiveQuests() == ""))) || (this.qMode == "q")))
            {
                if (this.qMode == "l")
                {
                    this.qIDs = this.world.getActiveQuests().split(",");
                }
                else
                {
                    this.qIDs = [];
                    _local_1 = 0;
                    while (_local_1 < this.sIDs.length)
                    {
                        this.qIDs.push(this.sIDs[_local_1]);
                        _local_1++;
                    };
                    _local_2 = 0;
                    while (_local_2 < this.tIDs.length)
                    {
                        if (((this.world.isQuestInProgress(this.tIDs[_local_2])) && (this.qIDs.indexOf(this.tIDs[_local_2]) == -1)))
                        {
                            this.qIDs.push(this.tIDs[_local_2]);
                        };
                        _local_2++;
                    };
                };
                this.world.checkAllQuestStatus();
                this.buildQuestList();
            }
            else
            {
                this.showEmptyList();
            };
            if (this.mc.cnt.bg.btnPin.visible)
            {
                this.mc.cnt.strTitle.x = 53;
                this.mc.cnt.strTitle.width = 0x0100;
            }
            else
            {
                this.mc.cnt.strTitle.x = 42;
                this.mc.cnt.strTitle.width = 270;
            };
            if (this.qMode == "l")
            {
                this.mc.cnt.strTitle.htmlText = 'Current Quests<font color="#FF0000">:</font>';
            };
            if (this.qMode == "q")
            {
                this.mc.cnt.strTitle.htmlText = 'Available Quests<font color="#FF0000">:</font>';
            };
            this.mc.cnt.qList.visible = true;
            this.mc.cnt.qList.mHi.visible = false;
            this.mc.cnt.mouseChildren = true;
        }

        private function isQuestAvailable(_arg_1:Object):Boolean
        {
            if (_arg_1 != null)
            {
                if (((!(_arg_1.bGuild == null)) && (_arg_1.bGuild == 1)))
                {
                    if (this.rootClass.world.myAvatar.objData.guild == null)
                    {
                        return (false);
                    };
                    if (((_arg_1.iReqRep > 0) && (this.rootClass.world.myAvatar.objData.guild.guildRep < _arg_1.iReqRep)))
                    {
                        return (false);
                    };
                };
                if ((((((((!(_arg_1.sField == null)) && (!(this.world.getAchievement(_arg_1.sField, _arg_1.iIndex) == 0))) || (_arg_1.iLvl > this.world.myAvatar.objData.intLevel)) || ((_arg_1.bUpg == 1) && (!(this.world.myAvatar.isUpgraded())))) || ((_arg_1.iSlot >= 0) && (this.world.getQuestValue(_arg_1.iSlot) < (Math.abs(_arg_1.iValue) - 1)))) || ((_arg_1.iClass > 0) && (this.world.myAvatar.getCPByID(_arg_1.iClass) < _arg_1.iReqCP))) || ((_arg_1.FactionID > 1) && (this.world.myAvatar.getRep(_arg_1.FactionID) < _arg_1.iReqRep))))
                {
                    return (false);
                };
                if (((_arg_1.QuestID == 3190) && (!(this.world.myAvatar.isUpgraded()))))
                {
                    if (this.world.getQuestValue(43) < 3)
                    {
                        return (false);
                    };
                    if (this.world.getQuestValue(21) < 26)
                    {
                        return (false);
                    };
                    if (this.world.getQuestValue(22) < 35)
                    {
                        return (false);
                    };
                    if (this.world.getQuestValue(25) < 22)
                    {
                        return (false);
                    };
                    if (this.world.getQuestValue(26) < 23)
                    {
                        return (false);
                    };
                    if (this.world.getQuestValue(27) < 14)
                    {
                        return (false);
                    };
                    if (this.world.getQuestValue(32) < 35)
                    {
                        return (false);
                    };
                    if (this.world.getQuestValue(36) < 28)
                    {
                        return (false);
                    };
                    if (((this.world.getQuestValue(51) < 34) && (this.world.getQuestValue(52) < 34)))
                    {
                        return (false);
                    };
                    if (this.world.getQuestValue(100) < 15)
                    {
                        return (false);
                    };
                    if (this.world.getQuestValue(117) < 17)
                    {
                        return (false);
                    };
                    if (this.world.getQuestValue(131) < 27)
                    {
                        return (false);
                    };
                    if (this.world.getQuestValue(122) < 35)
                    {
                        return (false);
                    };
                };
                return (true);
            };
            return (false);
        }

        private function getQuestListA():void
        {
            var _local_2:*;
            this.qla = [];
            var _local_1:int;
            while (_local_1 < this.qIDs.length)
            {
                _local_2 = this.world.questTree[this.qIDs[_local_1]];
                this.qla.push(this.isQuestAvailable(_local_2));
                _local_1++;
            };
        }

        private function getQuestListB():void
        {
            var _local_2:*;
            this.qlb = [];
            var _local_1:int;
            while (_local_1 < this.qIDs.length)
            {
                _local_2 = this.world.questTree[this.qIDs[_local_1]];
                this.qlb.push(this.isQuestAvailable(_local_2));
                _local_1++;
            };
        }

        private function nextQuestAvailable():Object
        {
            var _local_1:Object;
            var _local_2:int;
            while (_local_2 < this.qIDs.length)
            {
                if (((this.qla[_local_2] == false) && (this.qlb[_local_2] == true)))
                {
                    _local_1 = this.world.questTree[this.qIDs[_local_2]];
                };
                _local_2++;
            };
            return (_local_1);
        }

        private function hasRequiredItemsForQuest(_arg_1:Object):Boolean
        {
            var _local_2:int;
            var _local_3:*;
            var _local_4:int;
            if (((!(_arg_1.reqd == null)) && (_arg_1.reqd.length > 0)))
            {
                _local_2 = 0;
                while (_local_2 < _arg_1.reqd.length)
                {
                    _local_3 = _arg_1.reqd[_local_2].ItemID;
                    _local_4 = int(_arg_1.reqd[_local_2].iQty);
                    if (((this.rootClass.world.invTree[_local_3] == null) || (int(this.rootClass.world.invTree[_local_3].iQty) < _local_4)))
                    {
                        return (false);
                    };
                    _local_2++;
                };
            };
            return (true);
        }

        private function getQuestValidationString(_arg_1:Object):String
        {
            var _local_2:int;
            var _local_3:*;
            var _local_4:int;
            var _local_5:*;
            var _local_6:String;
            var _local_7:int;
            var _local_8:Object;
            var _local_9:int;
            var _local_10:int;
            var _local_11:*;
            if (((!(_arg_1.sField == null)) && (!(this.world.getAchievement(_arg_1.sField, _arg_1.iIndex) == 0))))
            {
                if (_arg_1.sField == "im0")
                {
                    return ("Monthly Quests are only available once per month.");
                };
                if (_arg_1.sField == "iw0")
                {
                    return ("Weekly Quests reset every Friday morning.");
                };
                return ("Daily Quests are only available once per day.");
            };
            if (((_arg_1.bUpg == 1) && (!(this.world.myAvatar.isUpgraded()))))
            {
                return ("Upgrade is required for this quest!");
            };
            if (((_arg_1.iSlot >= 0) && (this.world.getQuestValue(_arg_1.iSlot) < (_arg_1.iValue - 1))))
            {
                return ("Quest has not been unlocked!");
            };
            if (_arg_1.iLvl > this.world.myAvatar.objData.intLevel)
            {
                return (("Unlocks at Level " + _arg_1.iLvl) + ".");
            };
            if (((_arg_1.iClass > 0) && (this.world.myAvatar.getCPByID(_arg_1.iClass) < _arg_1.iReqCP)))
            {
                _local_2 = this.rootClass.getRankFromPoints(_arg_1.iReqCP);
                _local_3 = (_arg_1.iReqCP - this.rootClass.arrRanks[(_local_2 - 1)]);
                if (_local_3 > 0)
                {
                    return (((((("Requires " + _local_3) + " Class Points on ") + _arg_1.sClass) + ", Rank ") + _local_2) + ".");
                };
                return ((((("Requires " + ((this.rootClass.litePreference.data.bDebugger) ? (("(" + _arg_1.iClass) + ") ") : "")) + _arg_1.sClass) + ", Rank ") + _local_2) + ".");
            };
            if (((_arg_1.FactionID > 1) && (this.world.myAvatar.getRep(_arg_1.FactionID) < _arg_1.iReqRep)))
            {
                _local_4 = this.rootClass.getRankFromPoints(_arg_1.iReqRep);
                _local_5 = (_arg_1.iReqRep - this.rootClass.arrRanks[(_local_4 - 1)]);
                if (_local_5 > 0)
                {
                    return (((((("Requires " + _local_5) + " Reputation for ") + _arg_1.sFaction) + ", Rank ") + _local_4) + ".");
                };
                return (((("Requires " + _arg_1.sFaction) + ", Rank ") + _local_4) + ".");
            };
            if (((!(_arg_1.reqd == null)) && (!(this.hasRequiredItemsForQuest(_arg_1)))))
            {
                _local_6 = "Required Item(s): ";
                _local_7 = 0;
                while (_local_7 < _arg_1.reqd.length)
                {
                    _local_8 = this.world.invTree[_arg_1.reqd[_local_7].ItemID];
                    _local_9 = _arg_1.reqd[_local_7].iQty;
                    if (_local_8.sES == "ar")
                    {
                        _local_10 = this.rootClass.getRankFromPoints(_local_9);
                        _local_11 = (_local_9 - this.rootClass.arrRanks[(_local_10 - 1)]);
                        if (_local_11 > 0)
                        {
                            _local_6 = (_local_6 + (_local_11 + " Class Points on "));
                        };
                        if (this.rootClass.litePreference.data.bDebugger)
                        {
                            _local_6 = (_local_6 + (("(" + _arg_1.reqd[_local_7].ItemID) + ")"));
                        };
                        _local_6 = (_local_6 + ((_local_8.sName + ", Rank ") + _local_10));
                    }
                    else
                    {
                        if (this.rootClass.litePreference.data.bDebugger)
                        {
                            _local_6 = (_local_6 + (("(" + _arg_1.reqd[_local_7].ItemID) + ")"));
                        };
                        _local_6 = (_local_6 + _local_8.sName);
                        if (_local_9 > 1)
                        {
                            _local_6 = (_local_6 + ("x" + _local_9));
                        };
                    };
                    _local_6 = (_local_6 + ", ");
                    _local_7++;
                };
                _local_6 = (_local_6.substr(0, (_local_6.length - 2)) + ".");
                return (_local_6);
            };
            return ("");
        }

        private function isOneTimeQuestDone(_arg_1:*):Boolean
        {
            return ((_arg_1.bOnce == 1) && ((_arg_1.iSlot < 0) || (this.world.getQuestValue(_arg_1.iSlot) >= _arg_1.iValue)));
        }

        private function buildQuestList():*
        {
            var _local_6:*;
            var _local_7:*;
            var _local_8:String;
            var _local_1:int;
            var _local_2:* = 0;
            while (_local_2 < this.qIDs.length)
            {
                _local_6 = this.world.questTree[this.qIDs[_local_2]];
                if (((!(_local_6 == null)) && (!(this.isOneTimeQuestDone(_local_6)))))
                {
                    _local_7 = this.mc.cnt.qList.addChild(new qProto());
                    _local_8 = ((this.rootClass.litePreference.data.bDebugger) ? (("(" + _local_6.QuestID) + ")") : "");
                    if (this.isQuestAvailable(_local_6))
                    {
                        _local_7.ti.htmlText = ((("<font color='#009900'><b>" + _local_8) + _local_6.sName) + "</b></font>");
                    }
                    else
                    {
                        _local_7.ti.htmlText = ((("<font color='#990000'><b>" + _local_8) + _local_6.sName) + "</b></font>");
                    };
                    _local_7.addEventListener(MouseEvent.CLICK, this.qListClick);
                    _local_7.QuestID = _local_6.QuestID;
                    if (_local_6.sTyp != null)
                    {
                        _local_7.ti.htmlText = (_local_7.ti.htmlText + ((' <font color="#888888">' + _local_6.sTyp) + "</font>"));
                    };
                    if (_local_6.status != null)
                    {
                        switch (_local_6.status)
                        {
                            case "p":
                                _local_7.ti.htmlText = (_local_7.ti.htmlText + "<font color='#888888'> - In progress</font>");
                                break;
                            case "c":
                                _local_7.ti.htmlText = (_local_7.ti.htmlText + "<font color='#99FF00'> - <b>Complete!</b></font>");
                                break;
                        };
                    };
                    _local_7.addEventListener(MouseEvent.MOUSE_OVER, this.iMouseOver, false, 0, true);
                    _local_7.addEventListener(MouseEvent.MOUSE_OUT, this.iMouseOut, false, 0, true);
                    _local_7.buttonMode = true;
                    _local_7.hit.alpha = 0;
                    _local_7.x = 10;
                    if (Mobile.active)
                    {
                        QuestLayout.row(_local_7, _local_1++);
                    }
                    else
                    {
                        _local_7.y = (_local_2 * 20);
                    };
                };
                _local_2++;
            };
            if (Mobile.active)
            {
                QuestLayout.rows(this.mc.cnt.qList, _local_1);
            };
            var _local_3:* = this.mc.cnt.scr;
            var _local_4:* = this.mc.cnt.bMask;
            var _local_5:* = this.mc.cnt.qList;
            _local_3.h.height = int(((_local_3.b.height / _local_5.height) * _local_3.b.height));
            this.hRun = (_local_3.b.height - _local_3.h.height);
            this.dRun = ((_local_5.height - _local_3.b.height) + 20);
            _local_3.h.y = 0;
            _local_5.oy = (_local_5.y = this.qly);
            _local_3.visible = false;
            _local_3.hit.alpha = 0;
            this.mDown = false;
            this.detachTouch();
            if (_local_5.height > _local_3.b.height)
            {
                _local_3.visible = true;
                _local_3.hit.addEventListener(MouseEvent.MOUSE_DOWN, this.scrDown, false, 0, true);
                _local_3.h.addEventListener(Event.ENTER_FRAME, this.hEF, false, 0, true);
                _local_5.addEventListener(Event.ENTER_FRAME, this.dEF, false, 0, true);
                this.qTouch = TouchScroll.attach(_local_5, this.touchPos, this.touchSet, this.touchMax);
            };
            this.mc.cnt.qList.iproto.visible = false;
        }

        private function qListClick(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            this.qData = this.world.questTree[_local_2.QuestID];
            _local_2.removeEventListener(MouseEvent.CLICK, this.qListClick);
            _local_2.removeEventListener(MouseEvent.MOUSE_OVER, this.iMouseOver);
            _local_2.removeEventListener(MouseEvent.MOUSE_OUT, this.iMouseOut);
            this.mc.cnt.gotoAndPlay("out");
            if (this.mc.cnt.qList.hasEventListener(Event.ENTER_FRAME))
            {
                this.mc.cnt.qList.removeEventListener(Event.ENTER_FRAME, this.dEF);
            };
            this.mc.cnt.qList.mouseEnabled = false;
            this.mc.cnt.qList.mouseChildren = false;
        }

        private function showEmptyList():*
        {
            var _local_1:* = this.mc.cnt.qList.addChild(new qProto());
            _local_1.ti.htmlText = "<font color=\"#DDDDDD\">You aren't on any quests!</font>";
            _local_1.hit.alpha = 0;
            _local_1.x = 10;
            this.mc.cnt.qList.iproto.visible = false;
            this.mc.cnt.scr.visible = false;
        }

        private function isOwned(_arg_1:Boolean, _arg_2:*):Boolean
        {
            var _local_3:*;
            for each (_local_3 in ((_arg_1) ? this.rootClass.world.myAvatar.houseitems : this.rootClass.world.myAvatar.items))
            {
                if (_local_3.ItemID == _arg_2)
                {
                    return (true);
                };
            };
            if (this.rootClass.world.bankinfo.isItemInBank(_arg_2))
            {
                return (true);
            };
            return (false);
        }

        public function getCount(_arg_1:String):int
        {
            var _local_2:*;
            if (this.rewardCount != -1)
            {
                return (this.rewardCount);
            };
            this.rewardCount = 0;
            for (_local_2 in this.qData.oRewards[_arg_1])
            {
                this.rewardCount++;
            };
            return (this.rewardCount);
        }

        public function showQuestDetail():*
        {
            var _local_2:String;
            var _local_3:Object;
            var _local_4:Object;
            var _local_10:*;
            var _local_13:String;
            var _local_14:*;
            var _local_15:*;
            var _local_16:*;
            var _local_17:Class;
            var _local_18:MovieClip;
            var _local_19:GlowFilter;
            var _local_20:Array;
            var _local_21:String;
            var _local_22:Object;
            var _local_23:MovieClip;
            var _local_24:Object;
            var _local_25:int;
            var _local_26:int;
            var _local_27:String;
            var _local_28:String;
            var _local_29:String;
            var _local_30:Object;
            var _local_31:Object;
            var _local_32:*;
            var _local_33:Class;
            var _local_34:DisplayObject;
            var _local_35:Rectangle;
            var _local_36:Number;
            var _local_37:detailedCheck;
            var _local_38:Rectangle;
            var _local_39:Rectangle;
            var _local_40:Rectangle;
            var _local_41:TextFormat;
            var _local_42:*;
            this.killStepper();
            TouchTargets.pad(this.mc.cnt.bg.btnClose);
            this.mc.cnt.bg.btnPin.visible = false;
            this.mc.cnt.bg.btnWiki.visible = true;
            if (this.mc.cnt.bg.btnWiki.visible)
            {
                this.mc.cnt.strTitle.x = 53;
                this.mc.cnt.strTitle.width = 0x0100;
            }
            else
            {
                this.mc.cnt.strTitle.x = 42;
                this.mc.cnt.strTitle.width = 270;
            };
            var _local_1:int;
            this.choiceID = -1;
            this.world.checkAllQuestStatus();
            this.mc.cnt.mouseChildren = true;
            this.mc.cnt.strTitle.text = this.qData.sName;
            var _local_5:* = this.mc.cnt.core;
            _local_5.strNote.autoSize = "left";
            _local_5.strNote.text = this.getQuestValidationString(this.qData);
            _local_5.strDesc.mouseWheelEnabled = false;
            _local_5.strReq.mouseWheelEnabled = false;
            _local_5.rewards.strRew.mouseWheelEnabled = false;
            _local_5.strDesc.autoSize = "left";
            _local_5.strReq.autoSize = "left";
            _local_5.rewards.strRew.autoSize = "left";
            if ((((this.qData.status == "c") && (this.tIDs.indexOf(String(this.qData.QuestID)) >= 0)) && (!(this.qData.sEndText == ""))))
            {
                _local_5.strDesc.text = this.qData.sEndText;
            }
            else
            {
                _local_5.strDesc.text = this.qData.sDesc;
            };
            _local_5.strReq.htmlText = "";
            if (((!(this.qData.turnin == null)) && (this.qData.turnin.length > 0)))
            {
                _local_13 = "";
                _local_1 = 0;
                while (_local_1 < this.qData.turnin.length)
                {
                    _local_14 = this.world.invTree[this.qData.turnin[_local_1].ItemID];
                    _local_15 = this.qData.oItems[this.qData.turnin[_local_1].ItemID].sName;
                    if (this.rootClass.litePreference.data.bDebugger)
                    {
                        _local_15 = ((("(" + this.qData.turnin[_local_1].ItemID) + ") ") + _local_15);
                    };
                    _local_16 = int(this.qData.turnin[_local_1].iQty);
                    if (_local_1 > 0)
                    {
                        _local_13 = (_local_13 + ",<br>");
                    };
                    if (_local_14.iQty < _local_16)
                    {
                        _local_13 = (_local_13 + ((((_local_15 + ' <font color="#888888">') + _local_14.iQty) + "/</font>") + _local_16));
                    }
                    else
                    {
                        _local_13 = (_local_13 + (((((('<font color="#888888">' + _local_15) + " ") + _local_14.iQty) + "/") + _local_16) + "</font>"));
                    };
                    _local_1++;
                };
                _local_5.strReq.htmlText = _local_13;
            };
            var _local_6:* = (this.qData.iGold + '<font color="#FFCC00"> gold</font><br>');
            _local_6 = (_local_6 + (this.qData.iExp + '<font color="#FF00FF"> xp</font>'));
            if (((this.qData.hasOwnProperty("metaValues")) && (this.qData.metaValues.hasOwnProperty("freeac"))))
            {
                _local_6 = (_local_6 + (("<br>" + this.qData.metaValues.freeac) + '<font color="#FFCC00"> ac</font>'));
            };
            if (((this.qData.FactionID > 1) && (this.qData.iRep > 0)))
            {
                _local_6 = (_local_6 + (((("<br>" + this.qData.iRep) + " <font color='#00FF66'>rep : ") + this.qData.sFaction) + "</font>"));
            };
            _local_5.rewards.strRew.htmlText = _local_6;
            if (_local_5.strNote.text == "")
            {
                _local_5.descTitle.y = 0;
            }
            else
            {
                _local_5.descTitle.y = ((_local_5.strNote.y + _local_5.strNote.textHeight) + 10);
            };
            _local_5.strDesc.y = (_local_5.descTitle.y + 15);
            _local_5.reqTitle.y = Math.round(((_local_5.strDesc.y + _local_5.strDesc.textHeight) + 10));
            _local_5.strReq.y = (_local_5.reqTitle.y + 15);
            _local_5.rewards.y = Math.round(((_local_5.strReq.y + _local_5.strReq.textHeight) + 10));
            var _local_7:Number = ((_local_5.rewards.y + _local_5.rewards.height) + 15);
            if (this.qData.oRewards != null)
            {
                _local_17 = this.world.getClass("DFrameMCcnt");
                _local_20 = ["itemsS", "itemsC", "itemsR", "itemsrand"];
                _local_1 = 0;
                while (_local_1 < _local_20.length)
                {
                    _local_21 = _local_20[_local_1];
                    switch (_local_21)
                    {
                        case "itemsS":
                        default:
                            _local_23 = _local_5.rewardsStatic;
                            break;
                        case "itemsC":
                            _local_23 = _local_5.rewardsChoice;
                            break;
                        case "itemsR":
                            _local_23 = _local_5.rewardsRoll;
                            break;
                        case "itemsrand":
                            _local_23 = _local_5.rewardsRandom;
                    };
                    if (this.qData.oRewards[_local_21] == null)
                    {
                        _local_23.visible = false;
                    }
                    else
                    {
                        _local_22 = this.qData.oRewards[_local_21];
                        _local_26 = 16;
                        for (_local_2 in _local_22)
                        {
                            _local_24 = _local_22[_local_2];
                            _local_25 = _local_24.iQty;
                            _local_18 = (_local_23.addChild(new (_local_17)()) as MovieClip);
                            _local_18.ItemID = _local_24.ItemID;
                            _local_18.strName.autoSize = "left";
                            _local_27 = ((this.rootClass.litePreference.data.bDebugger) ? (("(" + _local_24.ItemID) + ")") : "");
                            _local_18.strName.text = (_local_27 + _local_24.sName);
                            _local_18.strName.width = (_local_18.strName.textWidth + 6);
                            _local_28 = "100";
                            if (_local_21 != "itemsrand")
                            {
                                for each (_local_32 in this.qData.reward)
                                {
                                    if (((_local_32.ItemID == _local_18.ItemID) && (_local_32.iQty == _local_25)))
                                    {
                                        _local_28 = _local_32.iRate;
                                    };
                                };
                            };
                            if (_local_21 == "itemsrand")
                            {
                                _local_28 = Number((Number(_local_28) / this.getCount(_local_21))).toFixed(2).toString();
                            };
                            _local_18.strType.text = ((_local_28) ? (((_local_24.sType + " (") + _local_28) + "%)") : _local_24.sType);
                            _local_18.strType.width = 100;
                            _local_18.strRate.visible = false;
                            _local_18.bg.width = (int(_local_18.strName.textWidth) + 75);
                            if (_local_18.bg.width < 175)
                            {
                                _local_18.bg.width = 175;
                            };
                            _local_18.fx1.width = _local_18.bg.width;
                            if (_local_25 > 1)
                            {
                                _local_18.strQ.text = ("x" + _local_25);
                                _local_18.strQ.x = ((_local_18.bg.width - _local_18.strQ.width) - 7);
                                _local_18.strQ.visible = true;
                            }
                            else
                            {
                                _local_18.strQ.x = 0;
                                _local_18.strQ.visible = false;
                            };
                            _local_18.bg.filters = [];
                            _local_18.icon.removeAllChildren();
                            _local_29 = "";
                            if (_local_24.sType.toLowerCase() == "enhancement")
                            {
                                _local_29 = this.rootClass.getIconBySlot(_local_24.sES);
                            }
                            else
                            {
                                if ((((_local_24.sIcon == null) || (_local_24.sIcon == "")) || (_local_24.sIcon == "none")))
                                {
                                    if (_local_24.sLink.toLowerCase() != "none")
                                    {
                                        _local_29 = "iidesign";
                                    }
                                    else
                                    {
                                        _local_29 = "iibag";
                                    };
                                }
                                else
                                {
                                    _local_29 = _local_24.sIcon;
                                };
                            };
                            try
                            {
                                _local_33 = (this.world.getClass(_local_29) as Class);
                                _local_34 = _local_18.icon.addChild(new (_local_33)());
                                _local_34.scaleX = (_local_34.scaleY = ((String(_local_24.sType).toLowerCase() == "misc") ? 0.25 : 0.5));
                                _local_35 = _local_34.getBounds(_local_18.icon);
                                if (((_local_35.width > 30) || (_local_35.height > 30)))
                                {
                                    _local_36 = (30 / Math.max(_local_35.width, _local_35.height));
                                    _local_34.scaleX = (_local_34.scaleX * _local_36);
                                    _local_34.scaleY = (_local_34.scaleY * _local_36);
                                };
                                _local_18.icon.filters = [];
                                if (this.isOwned(_local_24.bHouse, _local_24.ItemID))
                                {
                                    _local_37 = new detailedCheck();
                                    _local_18.icon.addChild(_local_37);
                                    _local_38 = _local_37.getBounds(_local_37);
                                    _local_39 = _local_34.getBounds(_local_18.icon);
                                    if (_local_38.height > 0)
                                    {
                                        _local_37.scaleX = (_local_37.scaleY = (_local_39.height / _local_38.height));
                                    };
                                    _local_40 = _local_37.getBounds(_local_18.icon);
                                    _local_37.x = (_local_37.x + (((_local_39.x + (_local_39.width / 2)) - (_local_40.x + (_local_40.width / 2))) + (_local_39.height / 2)));
                                    _local_37.y = (_local_37.y + ((_local_39.y + (_local_39.height / 2)) - (_local_40.y + (_local_40.height / 2))));
                                };
                            }
                            catch(e:Error)
                            {
                            };
                            _local_18.y = _local_26;
                            _local_26 = (_local_26 + Math.round((_local_18.height + 8)));
                            if ((((((_local_21 == "itemsC") && (!(this.qMode == "l"))) && (!(this.qData.status == null))) && (this.qData.status == "c")) && (this.tIDs.indexOf(String(this.qData.QuestID)) >= 0)))
                            {
                                _local_18.mouseEnabled = true;
                                _local_18.mouseChildren = false;
                                _local_18.buttonMode = true;
                                _local_18.addEventListener(MouseEvent.CLICK, this.btnRewardClick, false, 0, true);
                                TouchTargets.pad(_local_18, 0, Math.min(Mobile.touchPx(9), (_local_18.height + 8)));
                            };
                            if (_local_24.bCoins != 1)
                            {
                                _local_18.fadedAC.visible = false;
                            }
                            else
                            {
                                _local_18.fadedAC.x = (_local_18.bg.width - 72);
                            };
                            if (_local_24.bUpg)
                            {
                                _local_41 = _local_18.strName.defaultTextFormat;
                                _local_41.color = 16566089;
                                _local_18.strName.setTextFormat(_local_41);
                                _local_41 = _local_18.strQ.defaultTextFormat;
                                _local_41.color = 16566089;
                                _local_18.strQ.setTextFormat(_local_41);
                            };
                            for each (_local_31 in this.qData.oRewards)
                            {
                                for each (_local_32 in _local_31)
                                {
                                    if (_local_32.ItemID == _local_18.ItemID)
                                    {
                                        _local_30 = _local_32;
                                    };
                                };
                            };
                            if (!_local_18.hasEventListener(MouseEvent.CLICK))
                            {
                                _local_18.addEventListener(MouseEvent.CLICK, this.onRewardPreview, false, 0, true);
                            };
                        };
                    };
                    if (_local_23.visible)
                    {
                        _local_23.y = _local_7;
                        _local_7 = ((_local_23.y + _local_23.height) + 15);
                    };
                    _local_1++;
                };
            };
            this.rewardCount = -1;
            var _local_8:* = null;
            var _local_9:* = {};
            if (this.qMode != "l")
            {
                if (this.qData.status == null)
                {
                    _local_8 = this.mc.cnt.btns.dual;
                    this.mc.cnt.btns.tri.visible = false;
                    _local_9 = {
                        "b1":{
                            "txt":"Accept",
                            "fn":this.btnAccept
                        },
                        "b2":{
                            "txt":"Decline",
                            "fn":this.btnBack
                        }
                    };
                }
                else
                {
                    if (((this.qData.status == "c") && (this.tIDs.indexOf(String(this.qData.QuestID)) >= 0)))
                    {
                        _local_8 = this.mc.cnt.btns.tri;
                        this.mc.cnt.btns.dual.visible = false;
                        _local_9 = {
                            "b1":{
                                "txt":"Back",
                                "fn":this.btnBack
                            },
                            "b2":{
                                "txt":"Turn in!",
                                "fn":this.btnComplete
                            },
                            "b3":{
                                "txt":"Abandon",
                                "fn":this.btnAbandon
                            }
                        };
                    }
                    else
                    {
                        _local_8 = this.mc.cnt.btns.dual;
                        this.mc.cnt.btns.tri.visible = false;
                        _local_9 = {
                            "b1":{
                                "txt":"Back",
                                "fn":this.btnBack
                            },
                            "b2":{
                                "txt":"Abandon",
                                "fn":this.btnAbandon
                            }
                        };
                    };
                };
            }
            else
            {
                _local_8 = this.mc.cnt.btns.dual;
                this.mc.cnt.btns.tri.visible = false;
                _local_9 = {
                    "b1":{
                        "txt":"Back",
                        "fn":this.btnBack
                    },
                    "b2":{
                        "txt":"Abandon",
                        "fn":this.btnAbandon
                    }
                };
            };
            for (_local_10 in _local_9)
            {
                _local_42 = _local_8[_local_10];
                _local_42.buttonMode = true;
                _local_42.fx.visible = false;
                _local_42.ti.mouseEnabled = false;
                _local_42.addEventListener(MouseEvent.MOUSE_OVER, this.bMouseOver, false, 0, true);
                _local_42.addEventListener(MouseEvent.MOUSE_OUT, this.bMouseOut, false, 0, true);
                _local_42.ti.text = _local_9[_local_10].txt;
                _local_42.addEventListener(MouseEvent.CLICK, _local_9[_local_10].fn, false, 0, true);
                TouchTargets.pad(_local_42);
            };
            if (((((_local_8 == this.mc.cnt.btns.tri) && (this.qData.sField == null)) && (this.qData.bOnce == 0)) && (this.world.maximumQuestTurnIns(this.qData.QuestID) > 1)))
            {
                this.qStep = TurnInStepper.create(this.mc.cnt, _local_8.b2, _local_8.b1, this.world.maximumQuestTurnIns(this.qData.QuestID), _local_8.b2.ti);
                QuestLayout.fitStepper(this.mc.cnt, this.qStep);
            };
            var _local_11:* = this.mc.cnt.scr;
            var _local_12:* = this.mc.cnt.bMask;
            _local_11.h.height = int(((_local_11.b.height / _local_5.height) * _local_11.b.height));
            this.hRun = (_local_11.b.height - _local_11.h.height);
            this.dRun = ((_local_5.height - _local_11.b.height) + 20);
            _local_11.h.y = 0;
            _local_5.oy = (_local_5.y = this.qdy);
            _local_11.visible = false;
            _local_11.hit.alpha = 0;
            this.mDown = false;
            this.detachTouch();
            if (_local_5.height > _local_11.b.height)
            {
                _local_11.visible = true;
                _local_11.hit.addEventListener(MouseEvent.MOUSE_DOWN, this.scrDown, false, 0, true);
                _local_11.h.addEventListener(Event.ENTER_FRAME, this.hEF, false, 0, true);
                _local_5.addEventListener(Event.ENTER_FRAME, this.dEF, false, 0, true);
                this.qTouch = TouchScroll.attach(_local_5, this.touchPos, this.touchSet, this.touchMax);
                QuestLayout.detailHit(_local_5, _local_11);
            };
            this.mc.cnt.addEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel, false, 0, true);
        }

        private function onRewardPreview(_arg_1:MouseEvent):void
        {
            var _local_2:Object;
            var _local_3:Object;
            var _local_5:Object;
            for each (_local_3 in this.qData.oRewards)
            {
                for each (_local_5 in _local_3)
                {
                    if (_local_5.ItemID == _arg_1.currentTarget.ItemID)
                    {
                        _local_2 = _local_5;
                    };
                };
            };
            if (this.rootClass.ui.getChildByName("qRewardPrev"))
            {
                this.rootClass.ui.getChildByName("qRewardPrev").fClose();
            };
            var _local_4:* = this.rootClass.ui.addChild(new qRewardPrev(_local_2));
            _local_4.world = this.rootClass.world;
            _local_4.rootClass = this.rootClass;
            _local_4.open();
        }

        private function killStepper():void
        {
            if (this.qStep != null)
            {
                this.qStep.destroy();
                this.qStep = null;
            };
            QuestLayout.unfit(this.mc.cnt);
        }

        private function detachTouch():void
        {
            if (this.qTouch != null)
            {
                this.qTouch.detach();
                this.qTouch = null;
            };
        }

        private function touchPos():Number
        {
            var _local_1:MovieClip = this.mc.cnt.scr;
            return ((this.hRun > 0) ? ((_local_1.h.y / this.hRun) * this.dRun) : 0);
        }

        private function touchSet(_arg_1:Number):void
        {
            var _local_2:MovieClip = this.mc.cnt.scr;
            if (this.dRun > 0)
            {
                _local_2.h.y = ((_arg_1 / this.dRun) * this.hRun);
            };
        }

        private function touchMax():Number
        {
            return (Math.max(0, this.dRun));
        }

        private function onWheel(_arg_1:MouseEvent):void
        {
            var _local_2:MovieClip = this.mc.cnt.scr;
            if (((!(_local_2)) || (!(_local_2.visible))))
            {
                return;
            };
            _local_2.h.y = (_local_2.h.y + ((_arg_1.delta * -1) * 3));
            if (_local_2.h.y < 0)
            {
                _local_2.h.y = 0;
            };
            if ((_local_2.h.y + _local_2.h.height) > _local_2.b.height)
            {
                _local_2.h.y = int((_local_2.b.height - _local_2.h.height));
            };
        }

        private function scrDown(_arg_1:MouseEvent):*
        {
            this.mbY = int(mouseY);
            this.mhY = int(MovieClip(_arg_1.currentTarget.parent).h.y);
            this.mDown = true;
            stage.addEventListener(MouseEvent.MOUSE_UP, this.scrUp, false, 0, true);
        }

        private function scrUp(_arg_1:MouseEvent):*
        {
            this.mDown = false;
            stage.removeEventListener(MouseEvent.MOUSE_UP, this.scrUp);
        }

        private function hEF(_arg_1:Event):*
        {
            var _local_2:*;
            if (this.mDown)
            {
                _local_2 = MovieClip(_arg_1.currentTarget.parent);
                this.mbD = (int(mouseY) - this.mbY);
                _local_2.h.y = (this.mhY + this.mbD);
                if ((_local_2.h.y + _local_2.h.height) > _local_2.b.height)
                {
                    _local_2.h.y = int((_local_2.b.height - _local_2.h.height));
                };
                if (_local_2.h.y < 0)
                {
                    _local_2.h.y = 0;
                };
            };
        }

        private function dEF(_arg_1:Event):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget.parent).scr;
            var _local_3:* = MovieClip(_arg_1.currentTarget);
            var _local_4:* = (-(_local_2.h.y) / this.hRun);
            var _local_5:* = (int((_local_4 * this.dRun)) + _local_3.oy);
            if (Math.abs((_local_5 - _local_3.y)) > 0.2)
            {
                _local_3.y = (_local_3.y + ((_local_5 - _local_3.y) / 4));
            }
            else
            {
                _local_3.y = _local_5;
            };
        }

        public function killDetailUI():*
        {
            if (this.mc.cnt.core.hasEventListener(Event.ENTER_FRAME))
            {
                this.mc.cnt.core.removeEventListener(Event.ENTER_FRAME, this.dEF);
            };
        }

        public function turninResult(_arg_1:String):*
        {
            this.getQuestListB();
            this.qData = null;
            if (this.mc.cnt.currentLabel == "hold")
            {
                if (_arg_1 == "pass")
                {
                    this.qData = this.nextQuestAvailable();
                };
                this.mc.cnt.gotoAndPlay("back");
            };
        }

        private function xClick(_arg_1:MouseEvent):*
        {
            this.fClose();
            if (this.rootClass.ui.getChildByName("qRewardPrev"))
            {
                this.rootClass.ui.getChildByName("qRewardPrev").fClose();
            };
        }

        public function fClose():void
        {
            this.detachTouch();
            this.killStepper();
            this.mc.cnt.bg.btnClose.removeEventListener(MouseEvent.CLICK, this.xClick);
            stage.focus = stage;
            this.mc.parent.removeChild(this.mc);
        }

        private function btnAccept(_arg_1:MouseEvent):*
        {
            var _local_3:*;
            var _local_2:* = this.getQuestValidationString(this.qData);
            if ((((this.qData.hasOwnProperty("sMeta")) && (!(this.qData.sMeta.indexOf("EmailConfirm") == -1))) && (this.world.myAvatar.objData.intActivationFlag < 5)))
            {
                this.rootClass.MsgBox.notify("Confirmed Contact Email Address Required");
            }
            else
            {
                if (_local_2 != "")
                {
                    MovieClip(Game.root).MsgBox.notify(_local_2);
                }
                else
                {
                    if (this.world.coolDown("acceptQuest"))
                    {
                        _local_3 = MovieClip(_arg_1.currentTarget);
                        this.setCT(_local_3.bg, 43775);
                        _local_3.removeEventListener(MouseEvent.CLICK, this.btnAccept);
                        _local_3.removeEventListener(MouseEvent.MOUSE_OVER, this.bMouseOver);
                        _local_3.removeEventListener(MouseEvent.MOUSE_OUT, this.bMouseOut);
                        this.world.acceptQuest(this.qData.QuestID);
                        this.qData = null;
                    };
                };
            };
        }

        private function btnAbandon(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            this.world.abandonQuest(this.qData.QuestID);
            this.setCT(_local_2.bg, 0xFF0000);
            _local_2.removeEventListener(MouseEvent.CLICK, this.btnAbandon);
            _local_2.removeEventListener(MouseEvent.MOUSE_OVER, this.bMouseOver);
            _local_2.removeEventListener(MouseEvent.MOUSE_OUT, this.bMouseOut);
            this.killStepper();
            this.qData = null;
            this.mc.cnt.gotoAndPlay("back");
        }

        private function btnComplete(_arg_1:MouseEvent):*
        {
            var _local_2:*;
            var _local_3:int;
            if (((this.world.coolDown("tryQuestComplete")) && (this.world.canTurnInQuest(this.qData.QuestID))))
            {
                if (((!(this.qData.oRewards.itemsC == null)) && (this.choiceID == -1)))
                {
                    this.rootClass.addUpdate("Please choose a reward before turning the quest in!");
                    this.rootClass.chatF.pushMsg("warning", "Please choose a reward before turning the quest in!", "SERVER", "", 0);
                    return;
                };
                _local_2 = MovieClip(_arg_1.currentTarget);
                this.setCT(_local_2.bg, 0xFF00);
                _local_2.removeEventListener(MouseEvent.CLICK, this.btnComplete);
                _local_2.removeEventListener(MouseEvent.MOUSE_OVER, this.bMouseOver);
                _local_2.removeEventListener(MouseEvent.MOUSE_OUT, this.bMouseOut);
                _local_3 = ((this.qStep != null) ? this.qStep.value : 1);
                this.killStepper();
                this.mc.cnt.gotoAndPlay("hold");
                this.getQuestListA();
                this.world.tryQuestComplete(this.qData.QuestID, this.choiceID, false, _local_3);
            };
        }

        private function btnBack(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            this.setCT(_local_2.bg, 0xAAAAAA);
            _local_2.removeEventListener(MouseEvent.CLICK, this.btnBack);
            _local_2.removeEventListener(MouseEvent.MOUSE_OVER, this.bMouseOver);
            _local_2.removeEventListener(MouseEvent.MOUSE_OUT, this.bMouseOut);
            this.killStepper();
            this.mc.cnt.mouseChildren = false;
            this.qData = null;
            this.mc.cnt.gotoAndPlay("back");
        }

        private function btnRewardClick(_arg_1:MouseEvent):void
        {
            var _local_4:MovieClip;
            var _local_2:MovieClip = (_arg_1.currentTarget as MovieClip);
            var _local_3:MovieClip = (_local_2.parent as MovieClip);
            this.choiceID = _local_2.ItemID;
            var _local_5:int;
            while (_local_5 < _local_3.numChildren)
            {
                _local_4 = (_local_3.getChildAt(_local_5) as MovieClip);
                if (!((((_local_4 == null) || (_local_4.ItemID == undefined)) || (!("bg" in _local_4))) || (_local_4.bg == null)))
                {
                    _local_4.bg.filters = ((this.choiceID == _local_4.ItemID) ? [CHOICE_GLOW] : []);
                };
                _local_5++;
            };
        }

        private function bMouseOver(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            _local_2.fx.visible = true;
        }

        private function bMouseOut(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            _local_2.fx.visible = false;
        }

        private function setCT(_arg_1:*, _arg_2:*):*
        {
            var _local_3:* = _arg_1.transform.colorTransform;
            _local_3.color = _arg_2;
            _arg_1.transform.colorTransform = _local_3;
        }

        private function iMouseOver(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            _local_2.parent.mHi.visible = true;
            _local_2.parent.mHi.y = _local_2.y;
        }

        private function iMouseOut(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            _local_2.parent.mHi.visible = false;
        }

        internal function frame7():*
        {
            stop();
        }

        internal function frame12():*
        {
        }

        internal function frame16():*
        {
            this.fClose();
        }


    }
}//package 

