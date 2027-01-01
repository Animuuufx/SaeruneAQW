// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFElementListItemItem

package 
{
    import liteAssets.draw.detailedCheck;
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.geom.ColorTransform;
    import flash.filters.GlowFilter;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import flash.filters.*;

    public class LPFElementListItemItem extends LPFElementListItem 
    {

        private const MAX_SELECTED:int = 100;

        public var check:detailedCheck;
        public var eqpBG:MovieClip;
        public var hit:MovieClip;
        public var icon:MovieClip;
        public var iconAC:LPFIconAC;
        public var iconRing:LPFIconRing;
        public var selBG:MovieClip;
        public var tLevel:TextField;
        public var tName:TextField;
        public var wearBG:MovieClip;
        public var sel:Boolean = false;
        private var rootClass:MovieClip;
        private var allowDesel:Boolean = false;
        private var bLimited:Boolean = false;
        private var multiSelect:Boolean = false;
        private var redCT:ColorTransform = new ColorTransform(1, 1, 1, 1, 96, 0, 0, 0);
        private var greenCT:ColorTransform = new ColorTransform(1, 1, 1, 1, 0, 96, 0, 0);
        private var blueCT:ColorTransform = new ColorTransform(1, 1, 1, 1, 0, 0, 96, 0);
        private var whiteCT:ColorTransform = new ColorTransform(1, 1, 1, 1, 64, 64, 64, 0);
        private var orangeCT:ColorTransform = new ColorTransform(1, 1, 1, 1, 96, 36, 0, 0);
        private var yellowCT:ColorTransform = new ColorTransform(1, 1, 1, 1, 96, 64, 24, 0);
        private var purpleCT:ColorTransform = new ColorTransform(1, 1, 1, 1, 96, 0, 96, 0);
        private var greyCT:ColorTransform = new ColorTransform(1, 1, 1, 1, 0, 0, 0, 0);
        private var blackoutCT:ColorTransform = new ColorTransform(0, 0, 0, 1, 0, 0, 0, 0);
        private var greyoutCT:ColorTransform = new ColorTransform(0, 0, 0, 1, 40, 40, 40, 0);
        private var staffFilter:GlowFilter = new GlowFilter(0xFFFF00, 1, 5, 5, 5, 1, false, true);
        private var mispricedFilter:GlowFilter = new GlowFilter(0xFF0000, 1, 5, 5, 5, 1, false, true);

        public function LPFElementListItemItem():void
        {
            this.check.visible = false;
            this.check.mouseEnabled = false;
            addEventListener(MouseEvent.CLICK, this.onClick, false, 0, true);
            addEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver, false, 0, true);
            addEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut, false, 0, true);
        }

        override public function fOpen(_arg_1:Object):void
        {
            fData = _arg_1.fData;
            if (("eventType" in _arg_1))
            {
                eventType = _arg_1.eventType;
            };
            if (("allowDesel" in _arg_1))
            {
                this.allowDesel = (_arg_1.allowDesel == true);
            };
            if (("bLimited" in _arg_1))
            {
                this.bLimited = (_arg_1.bLimited == true);
            };
            if (("multiSelect" in _arg_1))
            {
                this.multiSelect = (_arg_1.multiSelect == true);
            };
            this.rootClass = MovieClip(stage.getChildAt(0));
            this.fDraw();
        }

        override protected function fDraw():void
        {
            var _local_4:Object;
            var _local_12:Number;
            var _local_13:Class;
            var _local_14:*;
            var _local_15:int;
            var _local_16:int;
            var _local_1:Object = this.rootClass.world.myAvatar.dataLeaf;
            var _local_2:int = (this.hit.width - 2);
            var _local_3:* = (("<font color='#FFFFFF'>" + fData.sName) + "</font>");
            if (fData.bUpg == 1)
            {
                _local_3 = (("<font color='#FCC749'>" + fData.sName) + "</font>");
            };
            if (((fData.iLvl > _local_1.intLevel) || ((!(fData.EnhLvl == null)) && (fData.EnhLvl > _local_1.intLevel))))
            {
                _local_3 = (("<font color='#FF0000'>" + fData.sName) + "</font>");
            };
            if (((this.bLimited) && (fData.iQtyRemain <= 0)))
            {
                _local_3 = (("<font color='#666666'>" + fData.sName) + "</font>");
            };
            this.tName.htmlText = _local_3;
            if (fData.iRty != null)
            {
            };
            if (this.rootClass.world.enhPatternTree == null)
            {
                this.rootClass.world.initPatternTree();
            };
            if (["Weapon", "he", "ar", "ba"].indexOf(fData.sES) > -1)
            {
                if (fData.PatternID != null)
                {
                    _local_4 = this.rootClass.world.enhPatternTree[fData.PatternID];
                };
                if (fData.EnhPatternID != null)
                {
                    _local_4 = this.rootClass.world.enhPatternTree[fData.EnhPatternID];
                };
                if (_local_4 != null)
                {
                };
            };
            if (this.bLimited)
            {
                this.tName.htmlText = (this.tName.htmlText + (("<font color='#AA0000'> x" + fData.iQtyRemain) + "</font>"));
            }
            else
            {
                if (fData.iStk > 1)
                {
                    this.tName.htmlText = (this.tName.htmlText + (("<font color='#999999'> x" + fData.iQty) + "</font>"));
                };
            };
            if (((fData.sES == "ar") && (fData.EnhID > 0)))
            {
                _local_12 = this.rootClass.getRankFromPoints(fData.iQty);
                this.tName.htmlText = (this.tName.htmlText + (("<font color='#999999'>, Rank " + _local_12) + "</font>"));
            };
            if (((!(fData.EnhLvl == null)) && (fData.EnhLvl > 0)))
            {
                this.tLevel.htmlText = (("<font color='#00CCFF'>" + fData.EnhLvl) + "</font>");
            }
            else
            {
                if (((!(fData.iLvl == null)) && (fData.iLvl > 0)))
                {
                    this.tLevel.htmlText = (("<font color='#FFFFFF'>" + fData.iLvl) + "</font>");
                }
                else
                {
                    this.tLevel.visible = false;
                };
            };
            this.iconAC.visible = false;
            if ((("bCoins" in fData) && (fData.bCoins == 1)))
            {
                this.iconAC.visible = true;
            };
            var _local_5:* = 23;
            var _local_6:* = 19;
            var _local_7:* = 13;
            var _local_8:* = 11;
            var _local_9:* = _local_5;
            var _local_10:* = _local_6;
            var _local_11:* = "";
            this.icon.removeAllChildren();
            this.icon.visible = false;
            try
            {
                if (fData.sType.toLowerCase() == "enhancement")
                {
                    _local_11 = this.rootClass.getIconBySlot(fData.sES);
                }
                else
                {
                    if (((fData.sType.toLowerCase() == "serveruse") || (fData.sType.toLowerCase() == "clientuse")))
                    {
                        if (((("sFile" in fData) && (fData.sFile.length > 0)) && (!(this.rootClass.world.getClass(fData.sFile) == null))))
                        {
                            _local_11 = fData.sFile;
                        }
                        else
                        {
                            _local_11 = fData.sIcon;
                        };
                    }
                    else
                    {
                        if ((((fData.sIcon == null) || (fData.sIcon == "")) || (fData.sIcon == "none")))
                        {
                            if (fData.sLink.toLowerCase() != "none")
                            {
                                _local_11 = "iidesign";
                            }
                            else
                            {
                                _local_11 = "iibag";
                            };
                        }
                        else
                        {
                            _local_11 = fData.sIcon;
                        };
                    };
                };
                try
                {
                    _local_13 = (this.rootClass.world.getClass(_local_11) as Class);
                    _local_14 = this.icon.addChild(new (_local_13)());
                    _local_9 = _local_14.width;
                    _local_10 = _local_14.height;
                    _local_15 = 0;
                    _local_16 = 0;
                    if (fData.sType.toLowerCase() == "enhancement")
                    {
                        _local_15 = int((((_local_5 - _local_7) / 4) - 1));
                        _local_16 = int((((_local_6 - _local_8) / 4) - 1));
                        _local_5 = _local_7;
                        _local_6 = _local_8;
                    };
                    if (_local_9 > _local_10)
                    {
                        _local_14.scaleX = (_local_14.scaleY = (_local_5 / _local_9));
                    }
                    else
                    {
                        _local_14.scaleX = (_local_14.scaleY = (_local_6 / _local_10));
                    };
                    _local_14.x = (-(_local_14.width / 2) + _local_15);
                    _local_14.y = (-(_local_14.height / 2) + _local_16);
                    this.icon.visible = true;
                }
                catch(e:Error)
                {
                };
                this.iconRing.visible = true;
                this.iconRing.y = (this.iconRing.y = 2);
                this.iconRing.width = (this.iconRing.height = 25);
                if (fData.sType.toLowerCase() == "enhancement")
                {
                    this.icon.transform.colorTransform = this.blackoutCT;
                }
                else
                {
                    if (((!(fData.EnhLvl == null)) && (fData.EnhLvl > 0)))
                    {
                        this.iconRing.width = (this.iconRing.height = 19);
                        this.iconRing.x = (this.iconRing.x + 3);
                        this.iconRing.y = (this.iconRing.y + 3);
                    }
                    else
                    {
                        this.iconRing.visible = false;
                        if (["Weapon", "he", "ar", "ba"].indexOf(fData.sES) > -1)
                        {
                            this.icon.transform.colorTransform = this.greyoutCT;
                        };
                    };
                };
                if (_local_4 != null)
                {
                    if (_local_4.hasOwnProperty("COLOR"))
                    {
                        this.iconRing.bg.transform.colorTransform = _local_4.COLOR;
                    }
                    else
                    {
                        this.iconRing.bg.transform.colorTransform = this.getCatCT(_local_4.sDesc);
                    };
                };
                this.wearBG.visible = false;
                this.eqpBG.visible = false;
                if (fData.bEquip)
                {
                    this.eqpBG.visible = true;
                }
                else
                {
                    if (((fData.hasOwnProperty("bWear")) && (fData.bWear)))
                    {
                        this.wearBG.visible = true;
                    };
                };
                this.selBG.alpha = 0;
                if (((this.rootClass.litePreference.data.bDebugger) && (!(this.rootClass.litePreference.data.dOptions["debugColor"]))))
                {
                    if (Number(fData.bStaff) == 1)
                    {
                        this.eqpBG.visible = true;
                        this.eqpBG.filters = [this.staffFilter];
                    }
                    else
                    {
                        this.eqpBG.filters = [];
                        if (((Number(fData.iCost) > 12000) && (Number(fData.bCoins) == 1)))
                        {
                            this.eqpBG.visible = true;
                            this.eqpBG.filters = [this.mispricedFilter];
                        }
                        else
                        {
                            if (Number(fData.iCost) == 0)
                            {
                                this.eqpBG.visible = true;
                                this.eqpBG.filters = [this.mispricedFilter];
                            };
                        };
                    };
                };
                buttonMode = true;
                mouseChildren = false;
            }
            catch(e)
            {
            };
        }

        override public function select():void
        {
            this.sel = true;
            if (this.multiSelect)
            {
                this.check.visible = true;
            }
            else
            {
                this.selBG.alpha = 1;
            };
        }

        override public function deselect():void
        {
            this.sel = false;
            if (this.multiSelect)
            {
                this.check.visible = false;
            }
            else
            {
                this.selBG.alpha = 0;
            };
        }

        override protected function onClick(_arg_1:MouseEvent):void
        {
            var _local_2:MovieClip;
            if (!this.rootClass.isGreedyModalInStack())
            {
                if (this.multiSelect)
                {
                    if (this.sel)
                    {
                        this.deselect();
                    }
                    else
                    {
                        if (LPFFrameListViewTabbed(fParent).getSelected() < this.MAX_SELECTED)
                        {
                            this.select();
                        }
                        else
                        {
                            this.rootClass.MsgBox.notify((("You can only select up to a maximum of " + this.MAX_SELECTED) + " items."));
                        };
                    };
                }
                else
                {
                    if (!this.sel)
                    {
                        _local_2 = LPFFrameListViewTabbed(fParent).getListItemByiSel();
                        if (_local_2 != null)
                        {
                            _local_2.deselect();
                        };
                        this.select();
                    }
                    else
                    {
                        if (this.allowDesel)
                        {
                            this.deselect();
                        };
                    };
                };
                update();
            };
        }

        override protected function onMouseOver(_arg_1:MouseEvent):void
        {
            if (!this.sel)
            {
                this.selBG.alpha = 0.6;
            };
        }

        override protected function onMouseOut(_arg_1:MouseEvent):void
        {
            if (!this.sel)
            {
                this.selBG.alpha = 0;
            };
        }

        private function getCatCT(_arg_1:String):ColorTransform
        {
            var _local_2:ColorTransform = this.greyCT;
            if (_arg_1 == "M1")
            {
                _local_2 = this.redCT;
            };
            if (_arg_1 == "M2")
            {
                _local_2 = this.greenCT;
            };
            if (_arg_1 == "M3")
            {
                _local_2 = this.yellowCT;
            };
            if (_arg_1 == "C1")
            {
                _local_2 = this.blueCT;
            };
            if (_arg_1 == "C2")
            {
                _local_2 = this.whiteCT;
            };
            if (_arg_1 == "C3")
            {
                _local_2 = this.orangeCT;
            };
            if (_arg_1 == "S1")
            {
                _local_2 = this.purpleCT;
            };
            if (_arg_1 == "none")
            {
                _local_2 = this.greyCT;
            };
            return (_local_2);
        }

        override public function fClose():void
        {
            removeEventListener(MouseEvent.CLICK, this.onClick);
            removeEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver);
            removeEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut);
            this.icon.removeAllChildren();
            this.rootClass = null;
            super.fClose();
        }


    }
}//package 

