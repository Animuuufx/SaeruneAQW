// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFFrameEnhText

package 
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.display.Sprite;
    import flash.text.TextFormat;
    import flash.geom.ColorTransform;
    import flash.display.DisplayObject;
    import flash.events.MouseEvent;
    import liteAssets.draw.BoostIcons;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import liteAssets.draw.*;

    public class LPFFrameEnhText extends LPFFrame 
    {

        public var mcStats:MovieClip;
        public var tDesc:TextField;
        private var iSel:Object;
        private var eSel:Object;
        private var iEnh:Object;
        private var eEnh:Object;
        private var rootClass:MovieClip;
        private var curItem:Object;
        private var mcHeader:Sprite;
        private var descFmt:TextFormat;
        private var procTip:MovieClip;
        private var procTipID:int = 0;
        internal var mcContainer:MovieClip;

        public function LPFFrameEnhText():void
        {
            this.mcStats.sproto.visible = false;
            this.tDesc.embedFonts = MailArt.embedded();
            if (this.tDesc.embedFonts)
            {
                this.tDesc.antiAliasType = AntiAliasType.ADVANCED;
            };
            this.descFmt = MailArt.fmt(12, 0xDDDDDD);
            this.descFmt.leading = 2;
            this.tDesc.defaultTextFormat = this.descFmt;
            this.tDesc.autoSize = TextFieldAutoSize.LEFT;
            this.mcHeader = new Sprite();
            addChild(this.mcHeader);
        }

        public static function getEnhNameColor(_arg_1:Object):String
        {
            var _local_3:ColorTransform;
            if (((!(_arg_1 == null)) && (_arg_1.hasOwnProperty("COLOR"))))
            {
                _local_3 = (_arg_1.COLOR as ColorTransform);
                if (_local_3 != null)
                {
                    return ((("#" + toHex2(int(_local_3.redOffset))) + toHex2(int(_local_3.greenOffset))) + toHex2(int(_local_3.blueOffset)));
                };
            };
            var _local_2:String = (((!(_arg_1 == null)) && (!(_arg_1.sDesc == null))) ? String(_arg_1.sDesc) : "");
            switch (_local_2)
            {
                case "M1":
                    return ("#FF6B6B");
                case "M2":
                    return ("#7CFC00");
                case "M3":
                    return ("#FFD24A");
                case "C1":
                    return ("#6FB7FF");
                case "C2":
                    return ("#FFFFFF");
                case "C3":
                    return ("#FFA64D");
                case "S1":
                    return ("#C792EA");
            };
            return ("#CCCCCC");
        }

        private static function toHex2(_arg_1:int):String
        {
            var _local_2:String = (_arg_1 & 0xFF).toString(16).toUpperCase();
            if (_local_2.length < 2)
            {
                _local_2 = ("0" + _local_2);
            };
            return (_local_2);
        }


        override public function fOpen(_arg_1:Object):void
        {
            this.rootClass = MovieClip(stage.getChildAt(0));
            positionBy(_arg_1.r);
            this.iEnh = null;
            this.eEnh = null;
            if (("eventTypes" in _arg_1))
            {
                eventTypes = _arg_1.eventTypes;
            };
            this.fDraw();
            getLayout().registerForEvents(this, eventTypes);
        }

        private function closeTip():void
        {
            if ((((!(this.rootClass == null)) && (!(this.rootClass.ui == null))) && (!(this.rootClass.ui.ToolTip == null))))
            {
                this.rootClass.ui.ToolTip.close();
            };
        }

        override public function fClose():void
        {
            var _local_1:DisplayObject;
            this.closeTip();
            while (this.mcStats.numChildren > 1)
            {
                _local_1 = this.mcStats.getChildAt(1);
                this.mcStats.removeChildAt(1);
            };
            getLayout().unregisterFrame(this);
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        protected function fDraw():void
        {
            var _local_4:Object;
            var _local_5:String;
            var _local_6:TextField;
            var _local_7:TextField;
            var _local_8:String;
            var _local_9:TextField;
            var _local_10:String;
            var _local_11:Boolean;
            var _local_12:TextField;
            var _local_13:String;
            var _local_14:Object;
            var _local_15:TextField;
            var _local_16:Boolean;
            var _local_17:Number;
            var _local_18:Number;
            var _local_19:int;
            var _local_20:int;
            var _local_21:int;
            var _local_22:int;
            var _local_23:int;
            var _local_24:int;
            var _local_25:int;
            var _local_26:Object;
            var _local_27:int;
            var _local_28:int;
            var _local_29:String;
            var _local_1:* = "";
            var _local_2:int;
            var _local_3:int = (int(w) - 8);
            this.closeTip();
            while (this.mcHeader.numChildren > 0)
            {
                this.mcHeader.removeChildAt(0);
            };
            this.mcHeader.x = 2;
            this.mcHeader.y = 3;
            this.tDesc.x = 2;
            this.tDesc.y = 7;
            if (this.iSel != null)
            {
                if (["Weapon", "he", "ar", "ba"].indexOf(this.iSel.sES) > -1)
                {
                    this.rootClass.world.initPatternTree();
                    this.iEnh = null;
                    this.eEnh = null;
                    if (this.iSel.PatternID != null)
                    {
                        this.iEnh = this.rootClass.world.enhPatternTree[this.iSel.PatternID];
                    };
                    if (this.iSel.EnhPatternID != null)
                    {
                        this.iEnh = this.rootClass.world.enhPatternTree[this.iSel.EnhPatternID];
                    };
                    if (this.eSel != null)
                    {
                        if (this.eSel.sES == this.iSel.sES)
                        {
                            if (this.eSel.PatternID != null)
                            {
                                this.eEnh = this.rootClass.world.enhPatternTree[this.eSel.PatternID];
                            };
                            if (this.eSel.EnhPatternID != null)
                            {
                                this.eEnh = this.rootClass.world.enhPatternTree[this.eSel.EnhPatternID];
                            };
                            _local_5 = this.rootClass.getDisplayEnhName(this.eEnh);
                            if (this.eSel.iRty > 1)
                            {
                                _local_5 = (_local_5 + (" +" + (this.eSel.iRty - 1)));
                            };
                            if ((((this.eEnh) && (this.eEnh.hasOwnProperty("DIS"))) && (this.eEnh["DIS"])))
                            {
                                _local_5 = (_local_5 + (", " + this.rootClass.getDisplayEnhTraitName(this.eEnh)));
                            };
                            if (this.iEnh != null)
                            {
                                if (this.iEnh.hasOwnProperty("DIS"))
                                {
                                    _local_8 = "Forge";
                                }
                                else
                                {
                                    _local_8 = this.iEnh.sName;
                                };
                                if (this.iSel.EnhRty > 1)
                                {
                                    _local_8 = (_local_8 + (" +" + (this.iSel.EnhRty - 1)));
                                };
                                if (((this.iEnh.hasOwnProperty("DIS")) && (this.iEnh["DIS"])))
                                {
                                    _local_8 = (_local_8 + (", " + this.rootClass.getDisplayEnhTraitName(this.iEnh)));
                                };
                                _local_6 = this.buildHeaderLine("Current: ", _local_8, "#999999", 0, _local_3);
                            }
                            else
                            {
                                _local_6 = this.buildHeaderLine("Current: ", "No enhancement", "#00CCFF", 0, _local_3);
                            };
                            _local_7 = this.buildHeaderLine("New: ", _local_5, getEnhNameColor(this.eEnh), ((_local_6.y + _local_6.height) + 2), _local_3);
                            _local_2 = ((this.mcHeader.y + _local_7.y) + _local_7.height);
                        }
                        else
                        {
                            _local_9 = this.buildHeaderLine("Enhancement: ", "Enhancement type must match item slot!", "#00CCFF", 0, _local_3);
                            _local_2 = ((this.mcHeader.y + _local_9.y) + _local_9.height);
                        };
                    }
                    else
                    {
                        if (this.iEnh != null)
                        {
                            _local_10 = this.rootClass.getDisplayEnhName(this.iEnh);
                            if ((("EnhRty" in this.iSel) && (this.iSel.EnhRty > 1)))
                            {
                                _local_10 = (_local_10 + (" +" + (this.iSel.EnhRty - 1)));
                            }
                            else
                            {
                                if (((("iRty" in this.iSel) && (this.iSel.iRty < 10)) && (this.iSel.iRty > 1)))
                                {
                                    _local_10 = (_local_10 + (" +" + (this.iSel.iRty - 1)));
                                };
                            };
                            if (((this.iSel.ProcID) && (!(this.iEnh.hasOwnProperty("DIS")))))
                            {
                                switch (this.iSel.ProcID)
                                {
                                    case 2:
                                        _local_13 = "Spiral Carve";
                                        break;
                                    case 3:
                                        _local_13 = "Awe Blast";
                                        break;
                                    case 4:
                                        _local_13 = "Health Vamp";
                                        break;
                                    case 5:
                                        _local_13 = "Mana Vamp";
                                        break;
                                    case 6:
                                        _local_13 = "Powerword DIE";
                                        break;
                                    case 7:
                                        _local_13 = "Lacerate";
                                        break;
                                    case 8:
                                        _local_13 = "Smite";
                                        break;
                                    case 9:
                                        _local_13 = "Valiance";
                                        break;
                                    case 10:
                                        _local_13 = "Arcana's Concerto";
                                        break;
                                    case 11:
                                        _local_13 = "Acheron";
                                        break;
                                    case 12:
                                        _local_13 = "Elysium";
                                        break;
                                    case 13:
                                        _local_13 = "Praxis";
                                        break;
                                    case 14:
                                        _local_13 = "Dauntless";
                                        break;
                                    case 15:
                                        _local_13 = "Ravenous";
                                        break;
                                    default:
                                        _local_13 = "Unknown";
                                };
                                _local_14 = this.rootClass.procInfo[String(this.iSel.ProcID)];
                                _local_10 = (_local_10 + (", " + (((!(_local_14 == null)) && (!(_local_14.nam == null))) ? String(_local_14.nam) : _local_13)));
                            }
                            else
                            {
                                if (((this.iEnh.hasOwnProperty("DIS")) && (this.iEnh["DIS"])))
                                {
                                    _local_10 = (_local_10 + (", " + this.rootClass.getDisplayEnhTraitName(this.iEnh)));
                                };
                            };
                            _local_11 = (((this.iSel.ProcID) && (!(this.iEnh.hasOwnProperty("DIS")))) && (!(this.rootClass.procInfo[String(this.iSel.ProcID)] == null)));
                            _local_12 = this.buildHeaderLine("Enhancement: ", _local_10, getEnhNameColor(this.iEnh), 0, ((_local_11) ? (_local_3 - 34) : _local_3));
                            if (_local_11)
                            {
                                this.addProcTip(_local_12, int(this.iSel.ProcID));
                            };
                            _local_2 = ((this.mcHeader.y + _local_12.y) + _local_12.height);
                        }
                        else
                        {
                            _local_15 = this.buildHeaderLine("Enhancement: ", "No enhancement", "#00CCFF", 0, _local_3);
                            _local_2 = ((this.mcHeader.y + _local_15.y) + _local_15.height);
                        };
                    };
                    _local_4 = this.rootClass.copyObj(this.iSel);
                    if (this.eSel != null)
                    {
                        _local_4 = this.rootClass.copyObj(this.eSel);
                        if (this.iSel != null)
                        {
                            _local_4.sType = this.iSel.sType;
                            if (("EnhRty" in this.iSel))
                            {
                                _local_4.EnhRty = this.iSel.EnhRty;
                            };
                            if (("iRng" in this.iSel))
                            {
                                _local_4.iRng = this.iSel.iRng;
                            }
                            else
                            {
                                _local_4.iRng = 10;
                            };
                        };
                    };
                    if (_local_4.sES.toLowerCase() == "weapon")
                    {
                        _local_16 = (_local_4.sType.toLowerCase() == "enhancement");
                        if (_local_16)
                        {
                            _local_17 = _local_4.iDPS;
                        }
                        else
                        {
                            if (("EnhDPS" in _local_4))
                            {
                                _local_17 = _local_4.EnhDPS;
                            }
                            else
                            {
                                if (((!(this.eSel == null)) && ("iDPS" in this.eSel)))
                                {
                                    _local_17 = this.eSel.iDPS;
                                }
                                else
                                {
                                    _local_17 = -1;
                                };
                            };
                        };
                        if (_local_17 == 0)
                        {
                            _local_17 = 100;
                        };
                        if (_local_17 == -1)
                        {
                            _local_17 = 100;
                        };
                        _local_17 = (_local_17 / 100);
                        _local_18 = (("iRng" in _local_4) ? _local_4.iRng : 0);
                        _local_18 = (_local_18 / 100);
                        _local_19 = 0;
                        if (("iRty" in _local_4))
                        {
                            _local_19 = (_local_4.iRty - 1);
                        };
                        if (("EnhRty" in _local_4))
                        {
                            _local_19 = (_local_4.EnhRty - 1);
                        };
                        if (_local_16)
                        {
                            _local_20 = _local_4.iLvl;
                        }
                        else
                        {
                            if (("EnhLvl" in _local_4))
                            {
                                _local_20 = _local_4.EnhLvl;
                            }
                            else
                            {
                                if (((!(this.eSel == null)) && ("iLvl" in this.eSel)))
                                {
                                    _local_20 = this.eSel.iLvl;
                                }
                                else
                                {
                                    _local_20 = this.iSel.iLvl;
                                };
                            };
                        };
                        _local_21 = this.rootClass.getBaseHPByLevel((_local_20 + _local_19));
                        _local_22 = 20;
                        _local_23 = 2;
                        _local_24 = Math.round((((_local_21 / _local_22) * _local_17) * this.rootClass.PCDPSMod));
                        _local_25 = Math.round((_local_24 * _local_23));
                        _local_26 = this.rootClass.world.getAutoAttack();
                        _local_25 = (_local_25 * _local_26.damage);
                        _local_27 = Math.floor((_local_25 - (_local_25 * _local_18)));
                        _local_28 = Math.ceil((_local_25 + (_local_25 * _local_18)));
                        _local_29 = "";
                        if (((_local_4.sType.toLowerCase() == "enhancement") || (("EnhLvl" in _local_4) || (!(this.eSel == null)))))
                        {
                            _local_29 = (_local_29 + (_local_24 + " DPS"));
                        };
                        if (((!(_local_4.sType.toLowerCase() == "enhancement")) && (("EnhLvl" in _local_4) || (!(this.eSel == null)))))
                        {
                            _local_29 = (_local_29 + ((((((" ( " + _local_27) + "-") + _local_28) + ", ") + this.rootClass.numToStr((_local_26.cd / 1000), 1)) + " speed )"));
                        };
                        if (_local_29 != "")
                        {
                            _local_1 = (_local_1 + (("<font size='12' color='#DDDDDD'>" + _local_29) + "</font>"));
                        };
                    };
                }
                else
                {
                    _local_1 = "<font size='12' color='#BBBBBB'>Enhancement: </font><font size='12' color='#00CCFF'>This item cannot be enhanced.</font>";
                };
                if (_local_2 > 0)
                {
                    this.tDesc.y = (_local_2 + 2);
                };
                this.setHtml(this.tDesc, _local_1);
                this.showStats();
            }
            else
            {
                if (((!(MovieClip(getLayout()).iSel == null)) && (!(this.rootClass.doIHaveEnhancements()))))
                {
                    this.setHtml(this.tDesc, ("<font size='12' color='#FF0000'>You need an Enhancement!</font><br>" + "<font size='12' color='#FFFFFF'>No enhancments for this type of item were found in your backpack. Enhancements are used to power up your item. You can buy at shops or find them on monsters.</font>"));
                }
                else
                {
                    this.setHtml(this.tDesc, "No item selected.");
                };
                this.showStats();
            };
        }

        private function setHtml(_arg_1:TextField, _arg_2:String):void
        {
            _arg_1.embedFonts = MailArt.embedded();
            if (_arg_1 == this.tDesc)
            {
                _arg_1.defaultTextFormat = this.descFmt;
            };
            _arg_1.htmlText = MailArt.embedHtml(_arg_2);
            MailArt.cover(_arg_1);
        }

        private function buildHeaderLine(_arg_1:String, _arg_2:String, _arg_3:String, _arg_4:int, _arg_5:int):TextField
        {
            var _local_6:TextField = new TextField();
            _local_6.embedFonts = MailArt.embedded();
            if (_local_6.embedFonts)
            {
                _local_6.antiAliasType = AntiAliasType.ADVANCED;
            };
            _local_6.selectable = false;
            _local_6.multiline = false;
            _local_6.wordWrap = false;
            _local_6.autoSize = TextFieldAutoSize.LEFT;
            _local_6.mouseEnabled = false;
            _local_6.x = 0;
            _local_6.y = _arg_4;
            var _local_7:int = 13;
            this.setHtml(_local_6, (((((((((("<font face='Arial' size='" + _local_7) + "' color='#BBBBBB'><b>") + _arg_1) + "</b></font><font face='Arial' size='") + _local_7) + "' color='") + _arg_3) + "'><b>") + _arg_2) + "</b></font>"));
            while (((_local_6.textWidth > _arg_5) && (_local_7 > 10)))
            {
                _local_7--;
                this.setHtml(_local_6, (((((((((("<font face='Arial' size='" + _local_7) + "' color='#BBBBBB'><b>") + _arg_1) + "</b></font><font face='Arial' size='") + _local_7) + "' color='") + _arg_3) + "'><b>") + _arg_2) + "</b></font>"));
            };
            if (_local_6.textWidth > _arg_5)
            {
                _local_6.scaleX = (_local_6.scaleY = (_arg_5 / (_local_6.textWidth + 4)));
            };
            this.mcHeader.addChild(_local_6);
            return (_local_6);
        }

        private function addProcTip(_arg_1:TextField, _arg_2:int):void
        {
            this.procTip = new btnMoreInfo();
            this.procTipID = _arg_2;
            this.procTip.buttonMode = true;
            this.procTip.x = Math.round(((_arg_1.x + _arg_1.width) + 4));
            this.procTip.y = (_arg_1.y + Math.round(((_arg_1.height - this.procTip.height) / 2)));
            this.procTip.addEventListener(MouseEvent.MOUSE_OVER, this.onProcTipOver, false, 0, true);
            this.procTip.addEventListener(MouseEvent.MOUSE_OUT, this.onProcTipOut, false, 0, true);
            this.mcHeader.addChild(this.procTip);
        }

        private function onProcTipOver(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.openWith({"str":this.rootClass.procTipText(this.procTipID)});
        }

        private function onProcTipOut(_arg_1:MouseEvent):void
        {
            this.closeTip();
        }

        override public function notify(_arg_1:Object):void
        {
            if (_arg_1.eventType != "showItemListB")
            {
                if (_arg_1.eventType == "refreshItems")
                {
                    if (((!(this.iSel == _arg_1.fData.iSel)) && (!(this.iSel == _arg_1.fData.eSel))))
                    {
                        this.iSel = null;
                        this.eSel = null;
                    };
                }
                else
                {
                    if (_arg_1.eventType == "clearState")
                    {
                        this.iSel = null;
                        this.eSel = null;
                    }
                    else
                    {
                        this.iSel = _arg_1.fData.iSel;
                        this.eSel = _arg_1.fData.eSel;
                        if (((this.iSel == null) && (!(this.eSel == null))))
                        {
                            this.iSel = this.eSel;
                            this.eSel = null;
                        };
                    };
                };
            };
            this.fDraw();
        }

        private function showStats():void
        {
            var _local_2:Object;
            var _local_3:Object;
            var _local_9:Object;
            var _local_15:Sprite;
            var _local_16:TextField;
            var _local_17:TextField;
            var _local_18:TextField;
            var _local_19:TextField;
            var _local_26:TextField;
            var _local_27:Boolean;
            var _local_28:BoostIcons;
            this.closeTip();
            while (this.mcStats.numChildren > 1)
            {
                this.mcStats.removeChildAt(1);
            };
            var _local_1:* = (!(this.eSel == null));
            var _local_4:int;
            var _local_5:int;
            var _local_6:int;
            var _local_7:int;
            var _local_8:* = "";
            var _local_10:int = int(int((w / 3)));
            var _local_11:int = 20;
            var _local_12:int;
            var _local_13:int;
            var _local_14:int;
            var _local_20:uint;
            var _local_21:int;
            var _local_22:int;
            var _local_23:int;
            var _local_24:int;
            var _local_25:int;
            this.mcStats.x = 2;
            if (this.tDesc.text.length > 0)
            {
                this.mcStats.y = int(((this.tDesc.y + this.tDesc.height) + 3));
            }
            else
            {
                this.mcStats.y = int(this.tDesc.y);
            };
            if (((!(this.iSel == null)) && ((((!(this.iEnh == null)) || (!(this.eEnh == null))) && ((this.eSel == null) || (this.eSel.sES == this.iSel.sES))) || ((_local_1) && (this.eSel.sES == this.iSel.sES)))))
            {
                if (((_local_1) && (!(this.iEnh == null))))
                {
                    _local_2 = this.rootClass.getStatsA(this.eSel, this.iSel.sES);
                    _local_3 = this.rootClass.getStatsA(this.iSel, this.iSel.sES);
                }
                else
                {
                    _local_9 = this.rootClass.copyObj(this.iSel);
                    if (_local_1)
                    {
                        _local_9.EnhPatternID = this.eSel.PatternID;
                        _local_9.EnhLvl = this.eSel.iLvl;
                        _local_9.EnhRty = this.eSel.iRty;
                        _local_1 = false;
                    };
                    _local_2 = this.rootClass.getStatsA(_local_9, this.iSel.sES);
                };
                _local_4 = 0;
                while (_local_4 < this.rootClass.orderedStats.length)
                {
                    _local_8 = this.rootClass.orderedStats[_local_4];
                    _local_7 = 0;
                    if ((((_local_1) && (!(_local_3[("$" + _local_8)] == null))) && (_local_2[("$" + _local_8)] == null)))
                    {
                        _local_2[("$" + _local_8)] = 0;
                    };
                    if (_local_2[("$" + _local_8)] != null)
                    {
                        _local_6 = _local_2[("$" + _local_8)];
                        _local_15 = new Sprite();
                        if (((_local_1) && (!(_local_3[("$" + _local_8)] == null))))
                        {
                            _local_7 = _local_3[("$" + _local_8)];
                        }
                        else
                        {
                            _local_7 = 0;
                        };
                        if (_local_1)
                        {
                            _local_14 = (_local_6 - _local_7);
                            _local_12 = (_local_12 + _local_6);
                            _local_13 = (_local_13 + _local_7);
                            _local_20 = ((_local_14 > 0) ? 0x7CFC00 : ((_local_14 < 0) ? 16733525 : 0xFFFFFF));
                        }
                        else
                        {
                            _local_20 = 0xFFFFFF;
                        };
                        _local_21 = 11;
                        _local_22 = 13;
                        _local_23 = 12;
                        _local_24 = 14;
                        _local_16 = new TextField();
                        _local_16.autoSize = TextFieldAutoSize.LEFT;
                        _local_16.embedFonts = MailArt.embedded();
                        if (_local_16.embedFonts)
                        {
                            _local_16.antiAliasType = AntiAliasType.ADVANCED;
                        };
                        _local_16.selectable = false;
                        _local_16.mouseEnabled = false;
                        _local_16.defaultTextFormat = MailArt.fmt(_local_21, 0x999999, true);
                        _local_16.text = _local_8.toUpperCase();
                        _local_16.x = 0;
                        _local_16.y = 3;
                        _local_15.addChild(_local_16);
                        _local_17 = new TextField();
                        _local_17.autoSize = TextFieldAutoSize.LEFT;
                        _local_17.embedFonts = MailArt.embedded();
                        if (_local_17.embedFonts)
                        {
                            _local_17.antiAliasType = AntiAliasType.ADVANCED;
                        };
                        _local_17.selectable = false;
                        _local_17.mouseEnabled = false;
                        _local_17.y = 0;
                        _local_17.defaultTextFormat = MailArt.fmt(_local_24, _local_20, true);
                        _local_17.text = String(_local_6);
                        if (_local_1)
                        {
                            _local_18 = new TextField();
                            _local_18.autoSize = TextFieldAutoSize.LEFT;
                            _local_18.embedFonts = MailArt.embedded();
                            if (_local_18.embedFonts)
                            {
                                _local_18.antiAliasType = AntiAliasType.ADVANCED;
                            };
                            _local_18.selectable = false;
                            _local_18.mouseEnabled = false;
                            _local_18.defaultTextFormat = MailArt.fmt(_local_22, 0xAAAAAA);
                            _local_18.text = String(_local_7);
                            _local_19 = new TextField();
                            _local_19.autoSize = TextFieldAutoSize.LEFT;
                            _local_19.embedFonts = MailArt.embedded();
                            if (_local_19.embedFonts)
                            {
                                _local_19.antiAliasType = AntiAliasType.ADVANCED;
                            };
                            _local_19.selectable = false;
                            _local_19.mouseEnabled = false;
                            _local_19.defaultTextFormat = MailArt.fmt(_local_23, 0x777777);
                            _local_19.text = " → ";
                            MailArt.cover(_local_19);
                            _local_18.x = ((_local_16.x + _local_16.textWidth) + 3);
                            _local_18.y = (_local_17.y + (_local_17.height - _local_18.height));
                            _local_19.x = (_local_18.x + _local_18.textWidth);
                            _local_19.y = (_local_17.y + (_local_17.height - _local_19.height));
                            _local_17.x = (_local_19.x + _local_19.textWidth);
                            _local_25 = (_local_10 - 4);
                            while ((((_local_17.x + _local_17.textWidth) > _local_25) && ((((_local_21 > 10) || (_local_22 > 10)) || (_local_23 > 10)) || (_local_24 > 10))))
                            {
                                if (_local_21 > 10)
                                {
                                    _local_21--;
                                };
                                if (_local_22 > 10)
                                {
                                    _local_22--;
                                };
                                if (_local_23 > 10)
                                {
                                    _local_23--;
                                };
                                if (_local_24 > 10)
                                {
                                    _local_24--;
                                };
                                _local_16.setTextFormat(MailArt.fmt(_local_21, 0x999999, true));
                                _local_18.setTextFormat(MailArt.fmt(_local_22, 0xAAAAAA));
                                _local_19.embedFonts = MailArt.embedded();
                                _local_19.setTextFormat(MailArt.fmt(_local_23, 0x777777));
                                MailArt.cover(_local_19);
                                _local_17.setTextFormat(MailArt.fmt(_local_24, _local_20, true));
                                _local_18.x = ((_local_16.x + _local_16.textWidth) + 3);
                                _local_18.y = (_local_17.y + (_local_17.height - _local_18.height));
                                _local_19.x = (_local_18.x + _local_18.textWidth);
                                _local_19.y = (_local_17.y + (_local_17.height - _local_19.height));
                                _local_17.x = (_local_19.x + _local_19.textWidth);
                            };
                            _local_15.addChild(_local_18);
                            _local_15.addChild(_local_19);
                        }
                        else
                        {
                            _local_17.x = 30;
                        };
                        _local_15.addChild(_local_17);
                        _local_15.x = ((_local_5 % 3) * _local_10);
                        _local_15.y = (Math.floor((_local_5 / 3)) * _local_11);
                        _local_15.name = ("t" + _local_8);
                        this.mcStats.addChild(_local_15);
                        _local_5++;
                    };
                    _local_4++;
                };
                if (_local_1)
                {
                    _local_14 = (_local_12 - _local_13);
                    _local_26 = new TextField();
                    _local_26.autoSize = TextFieldAutoSize.LEFT;
                    _local_26.embedFonts = MailArt.embedded();
                    if (_local_26.embedFonts)
                    {
                        _local_26.antiAliasType = AntiAliasType.ADVANCED;
                    };
                    _local_26.selectable = false;
                    _local_26.mouseEnabled = false;
                    _local_26.defaultTextFormat = MailArt.fmt(12, ((_local_14 > 0) ? 0x7CFC00 : ((_local_14 < 0) ? 16733525 : 0xFFFFFF)), true);
                    _local_26.text = (("Total change: " + ((_local_14 >= 0) ? "+" : "")) + _local_14);
                    _local_26.x = 0;
                    _local_26.y = (2 * _local_11);
                    _local_26.name = "tTotalChange";
                    this.mcStats.addChild(_local_26);
                };
                this.mcStats.visible = true;
            }
            else
            {
                this.mcStats.visible = false;
            };
            if (((this.mcContainer) && (getChildByName("mcContainer"))))
            {
                removeChild(getChildByName("mcContainer"));
            };
            if (((this.mcContainer) && (this.mcStats.getChildByName("mcContainer"))))
            {
                this.mcStats.removeChild(this.mcStats.getChildByName("mcContainer"));
            };
            if (((((!(this.iSel == null)) && (!(this.iSel.sMeta == null))) && (!(this.iSel.sMeta is Number))) && (this.iSel.sMeta.indexOf(":") > -1)))
            {
                _local_27 = false;
                switch (this.iSel.sES)
                {
                    case "he":
                    case "ba":
                    case "Weapon":
                    case "pe":
                    case "co":
                    case "mi":
                        _local_27 = true;
                        break;
                };
                if (!_local_27)
                {
                    return;
                };
                this.iEnh = null;
                if (this.iSel.PatternID != null)
                {
                    this.iEnh = this.rootClass.world.enhPatternTree[this.iSel.PatternID];
                };
                if (this.iSel.EnhPatternID != null)
                {
                    this.iEnh = this.rootClass.world.enhPatternTree[this.iSel.EnhPatternID];
                };
                _local_28 = new BoostIcons(this.rootClass, this.iSel.sMeta, 30);
                if (_local_28.count == 0)
                {
                    return;
                };
                this.mcContainer = _local_28;
                this.mcContainer.name = "mcContainer";
                if (this.iEnh)
                {
                    this.mcContainer.y = (this.mcStats.height + 4);
                    this.mcStats.addChild(this.mcContainer);
                }
                else
                {
                    this.mcContainer.x = 2;
                    this.mcContainer.y = 20;
                    addChild(this.mcContainer);
                };
            };
        }

        private function onTTFieldMouseOver(_arg_1:MouseEvent):void
        {
            var _local_2:String = _arg_1.currentTarget.name;
            var _local_3:* = "";
            switch (_local_2)
            {
                case "tAP":
                    _local_3 = "Attack Power increases the effectiveness of your physical damage attacks.";
                    break;
                case "tSP":
                    _local_3 = "Magic Power increases the effectiveness of your magical damage attacks.";
                    break;
                case "tDmg":
                    _local_3 = "This is the damage you would expect to see on a normal melee hit, before any other modifiers.";
                    break;
                case "tHP":
                    _local_3 = "Your total Hit Points.  When these reach zero, you will need to wait a short time before being able to continue playing.";
                    break;
                case "tHitTF":
                    _local_3 = "Hit chance determines how likely you are to hit a target, before any other modifiers.";
                    break;
                case "tHasteTF":
                    _local_3 = "Haste reduces the cooldown on all of your attacks and spells, including Auto Attack, by a certain percentage (hard capped at 50%).";
                    break;
                case "tCritTF":
                    _local_3 = "Critical Strike chance increases the likelihood of dealing additional damage on a any attack.";
                    break;
                case "tDodgeTF":
                    _local_3 = "Evasion chance allows you to completely avoid incoming damage.";
                    break;
                case "tSTR":
                case "sl1":
                    _local_3 = "Strength increases Attack Power, which boosts physical damage. It also improves Critical Strike chance for melee classes.";
                    break;
                case "tINT":
                case "sl2":
                    _local_3 = "Intellect increases Magic Power, which boosts magical damage. It also improve Critical Strike chance for caster classes.";
                    break;
                case "tEND":
                case "sl3":
                    _local_3 = "Endurance directly contributes to your total Hit Points.  While very useful for all classes, some abilities work best with very high or very low total HP.";
                    break;
                case "tDEX":
                case "sl4":
                    _local_3 = "Dexterity is valuable to melee classes. It increases Haste, Hit chance, and Evasion chance. It increases only Evasion chance for caster classes.";
                    break;
                case "tWIS":
                case "sl5":
                    _local_3 = "Wisdom is valuable to caster classes. It increases Hit chance, Crit chance, and Evasion chance. It improves only Evasion chance for melee classes.";
                    break;
                case "tLCK":
                case "sl6":
                    _local_3 = "Luck increases your Critical Strike modifier value directly, and may have effects outside of combat.";
                    break;
            };
            this.rootClass.ui.ToolTip.openWith({"str":_local_3});
        }

        private function onTTFieldMouseOut(_arg_1:MouseEvent):void
        {
            this.rootClass.ui.ToolTip.close();
        }


    }
}//package 

