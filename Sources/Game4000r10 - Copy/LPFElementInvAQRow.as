// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFElementInvAQRow

package 
{
    import flash.display.Sprite;
    import flash.geom.Matrix;
    import flash.geom.ColorTransform;
    import flash.display.MovieClip;
    import flash.display.Shape;
    import flash.display.DisplayObject;
    import flash.geom.Rectangle;
    import flash.text.TextField;
    import flash.text.TextFormat;
    import flash.display.Graphics;
    import flash.display.*;
    import flash.geom.*;
    import liteAssets.draw.*;
    import flash.utils.*;

    public class LPFElementInvAQRow extends Sprite 
    {

        private static var iconCache:Object = {};
        private static var mtx:Matrix = new Matrix();
        private static var ringClass:Class = null;
        private static var ringClassChecked:Boolean = false;
        private static var acClass:Class = null;
        private static var acClassChecked:Boolean = false;
        private static const RING_COLOR_TYPES:Array = ["Weapon", "he", "ar", "ba"];
        public static const IDENTITY_CT:ColorTransform = new ColorTransform();
        public static const SILHOUETTE_CT:ColorTransform = new ColorTransform(0, 0, 0, 1, 34, 34, 34, 0);
        public static const SILHOUETTE_PREVIEW_CT:ColorTransform = new ColorTransform(0, 0, 0, 1, 74, 74, 74, 0);
        private static const SILHOUETTE_NAME:uint = 0x8A8A8A;
        private static const BLACKOUT_CT:ColorTransform = new ColorTransform(0, 0, 0, 1, 0, 0, 0, 0);
        private static const GREYOUT_CT:ColorTransform = new ColorTransform(0, 0, 0, 1, 40, 40, 40, 0);
        private static const RED_CT:ColorTransform = new ColorTransform(1, 1, 1, 1, 96, 0, 0, 0);
        private static const GREEN_CT:ColorTransform = new ColorTransform(1, 1, 1, 1, 0, 96, 0, 0);
        private static const YELLOW_CT:ColorTransform = new ColorTransform(1, 1, 1, 1, 96, 64, 24, 0);
        private static const BLUE_CT:ColorTransform = new ColorTransform(1, 1, 1, 1, 0, 0, 96, 0);
        private static const WHITE_CT:ColorTransform = new ColorTransform(1, 1, 1, 1, 64, 64, 64, 0);
        private static const ORANGE_CT:ColorTransform = new ColorTransform(1, 1, 1, 1, 96, 36, 0, 0);
        private static const PURPLE_CT:ColorTransform = new ColorTransform(1, 1, 1, 1, 96, 0, 96, 0);
        private static const GREY_CT:ColorTransform = new ColorTransform(1, 1, 1, 1, 0, 0, 0, 0);
        private static var lvlColW:Number = 0;
        private static var lvlNumW:Number = 0;

        public var item:Object;
        public var rowW:int = 200;
        public var priceText:String = null;
        public var priceCoins:Boolean = false;
        public var locked:Boolean = false;
        public var limitedStock:Boolean = false;
        public var markCheck:Boolean = false;
        public var silhouette:Boolean = false;
        public var lvlLabel:Boolean = true;
        private var rootClass:MovieClip;
        private var selected:Boolean = false;
        private var equipped:Boolean = false;
        private var hovered:Boolean = false;
        private var linkage:String = null;
        private var bg:Shape;
        private var ring:MovieClip;
        private var iconHolder:Sprite;
        private var acIcon:DisplayObject;
        private var acClip:Sprite;
        private var acRect:Rectangle = new Rectangle();
        private var checkMC:DisplayObject;
        private var lockIcon:DisplayObject;
        private var favStar:Shape;
        private var tfName:TextField;
        private var tfLvlLabel:TextField;
        private var tfLvl:TextField;
        private var tfPrice:TextField;
        private var fmtName:TextFormat;
        private var fmtSuffix:TextFormat;
        private var fmtPriceWhite:TextFormat;
        private var fmtPriceGoldSuffix:TextFormat;

        public function LPFElementInvAQRow():void
        {
            var natH:Number;
            super();
            mouseChildren = false;
            buttonMode = true;
            this.bg = new Shape();
            addChild(this.bg);
            var ringCls:Class = getIconRingClass();
            if (ringCls != null)
            {
                try
                {
                    this.ring = (new (ringCls)() as MovieClip);
                }
                catch(e:Error)
                {
                    ring = null;
                };
                if (this.ring != null)
                {
                    addChild(this.ring);
                };
            };
            this.iconHolder = new Sprite();
            this.iconHolder.mouseEnabled = false;
            this.iconHolder.mouseChildren = false;
            addChild(this.iconHolder);
            this.fmtName = MailArt.fmt(12, 0xCCCCCC, true);
            this.fmtSuffix = MailArt.fmt(12, 0x999999, true);
            this.tfName = makeTF(12, 0xCCCCCC, true);
            this.tfName.x = 38;
            addChild(this.tfName);
            var acCls:Class = getIconACClass();
            if (acCls != null)
            {
                try
                {
                    this.acIcon = (new (acCls)() as DisplayObject);
                }
                catch(e:Error)
                {
                    acIcon = null;
                };
                if (this.acIcon != null)
                {
                    natH = this.acIcon.height;
                    if (natH > 0)
                    {
                        this.acIcon.scaleX = (this.acIcon.scaleY = (LPFFrameInvAQ.ROW_H / natH));
                    };
                    this.acIcon.alpha = 0.4;
                    this.acClip = new Sprite();
                    this.acClip.mouseEnabled = (this.acClip.mouseChildren = false);
                    this.acClip.visible = false;
                    this.acClip.addChild(this.acIcon);
                    addChild(this.acClip);
                };
            };
            this.tfLvlLabel = makeTF(11, 0x888888);
            this.tfLvlLabel.text = "Lvl";
            addChild(this.tfLvlLabel);
            this.tfLvl = makeTF(12, 0xFFFFFF, true);
            if (lvlColW <= 0)
            {
                this.tfLvl.text = "999";
                lvlColW = ((this.tfLvlLabel.width + this.tfLvl.width) + 2);
                lvlNumW = this.tfLvl.width;
                this.tfLvl.text = "";
            };
            addChild(this.tfLvl);
            this.fmtPriceWhite = MailArt.fmt(12, 0xFFFFFF, true);
            this.fmtPriceGoldSuffix = MailArt.fmt(12, 0xE0B300, true);
            this.tfPrice = makeTF(12, 0xFFFFFF, true);
            this.tfPrice.visible = false;
            addChild(this.tfPrice);
            this.favStar = new Shape();
            this.favStar.graphics.lineStyle(1, FavStore.GOLD_DARK, 1, true);
            this.favStar.graphics.beginFill(FavStore.GOLD);
            FavStore.drawStar(this.favStar.graphics, 33, 7, 4.6);
            this.favStar.graphics.endFill();
            this.favStar.visible = false;
            addChild(this.favStar);
        }

        private static function getIconRingClass():Class
        {
            if (!ringClassChecked)
            {
                ringClassChecked = true;
                try
                {
                    ringClass = (getDefinitionByName("LPFIconRing") as Class);
                }
                catch(e:Error)
                {
                    ringClass = null;
                };
            };
            return (ringClass);
        }

        private static function getIconACClass():Class
        {
            if (!acClassChecked)
            {
                acClassChecked = true;
                try
                {
                    acClass = (getDefinitionByName("LPFIconAC") as Class);
                }
                catch(e:Error)
                {
                    acClass = null;
                };
            };
            return (acClass);
        }

        public static function makeTF(_arg_1:int, _arg_2:uint, _arg_3:Boolean=false, _arg_4:Boolean=false):TextField
        {
            return (MailArt.tf(_arg_1, _arg_2, _arg_3, _arg_4));
        }

        public static function setRuns(_arg_1:TextField, _arg_2:String, _arg_3:TextFormat, _arg_4:String, _arg_5:TextFormat):void
        {
            _arg_1.text = (_arg_2 + _arg_4);
            if (_arg_2.length > 0)
            {
                _arg_1.setTextFormat(_arg_3, 0, _arg_2.length);
            };
            if (_arg_4.length > 0)
            {
                _arg_1.setTextFormat(_arg_5, _arg_2.length, (_arg_2.length + _arg_4.length));
            };
        }

        public static function centerAt(_arg_1:DisplayObject, _arg_2:Number, _arg_3:Number):void
        {
            _arg_1.x = 0;
            _arg_1.y = 0;
            var _local_4:Rectangle = _arg_1.getBounds(_arg_1.parent);
            _arg_1.x = Math.round(((_arg_2 - _local_4.x) - (_local_4.width / 2)));
            _arg_1.y = Math.round(((_arg_3 - _local_4.y) - (_local_4.height / 2)));
        }

        private static function getCatCT(_arg_1:String):ColorTransform
        {
            switch (_arg_1)
            {
                case "M1":
                    return (RED_CT);
                case "M2":
                    return (GREEN_CT);
                case "M3":
                    return (YELLOW_CT);
                case "C1":
                    return (BLUE_CT);
                case "C2":
                    return (WHITE_CT);
                case "C3":
                    return (ORANGE_CT);
                case "S1":
                    return (PURPLE_CT);
            };
            return (GREY_CT);
        }


        public function bind(_arg_1:Object, _arg_2:MovieClip, _arg_3:Boolean, _arg_4:Boolean):void
        {
            this.item = _arg_1;
            this.rootClass = _arg_2;
            this.selected = _arg_3;
            this.equipped = _arg_4;
            this.drawBG();
            var _local_5:String = this.resolveLinkage(_arg_1);
            if (_local_5 != this.linkage)
            {
                this.linkage = _local_5;
                this.drawIcon();
            };
            this.drawRing();
            this.drawCheck();
            this.drawLock();
            this.drawText();
            this.favStar.visible = ((this.priceText == null) && (FavStore.has(_arg_1.ItemID)));
        }

        public function setHover(_arg_1:Boolean):void
        {
            if (this.hovered == _arg_1)
            {
                return;
            };
            this.hovered = _arg_1;
            if (this.item != null)
            {
                this.drawBG();
            };
        }

        public function destroy():void
        {
            if (parent != null)
            {
                parent.removeChild(this);
            };
            while (this.iconHolder.numChildren > 0)
            {
                this.iconHolder.removeChildAt(0);
            };
            this.bg.graphics.clear();
            this.item = null;
            this.rootClass = null;
            this.checkMC = null;
            this.lockIcon = null;
            this.linkage = null;
        }

        private function drawBG():void
        {
            var _local_1:Graphics = this.bg.graphics;
            var _local_2:int = LPFFrameInvAQ.ROW_H;
            _local_1.clear();
            mtx.createGradientBox(this.rowW, _local_2, (Math.PI / 2), 0, 0);
            _local_1.beginGradientFill(GradientType.LINEAR, [0x1B1B1B, 986895], [1, 1], [0, 0xFF], mtx);
            _local_1.drawRect(0, 0, this.rowW, _local_2);
            _local_1.endFill();
            _local_1.beginFill(0x262626);
            _local_1.drawRect(0, (_local_2 - 1), this.rowW, 1);
            _local_1.endFill();
            var _local_3:Boolean = ((this.equipped) && ((int(this.item.bEquip) == 1) || (this.item.bEquip === true)));
            var _local_4:Boolean = (((this.equipped) && (!(_local_3))) && ((int(this.item.bWear) == 1) || (this.item.bWear === true)));
            if (_local_3)
            {
                mtx.createGradientBox(this.rowW, _local_2, 0, 0, 0);
                _local_1.beginGradientFill(GradientType.LINEAR, [0x70008C, 0x70008C], [0, 1], [0, 0xFF], mtx);
                _local_1.drawRect(0, 0, this.rowW, _local_2);
                _local_1.endFill();
            }
            else
            {
                if (_local_4)
                {
                    mtx.createGradientBox(this.rowW, _local_2, 0, 0, 0);
                    _local_1.beginGradientFill(GradientType.LINEAR, [10773, 0x41A600], [0, 1], [0, 0xFF], mtx);
                    _local_1.drawRect(0, 0, this.rowW, _local_2);
                    _local_1.endFill();
                };
            };
            if (this.selected)
            {
                mtx.createGradientBox(this.rowW, _local_2, 0, 0, 0);
                _local_1.beginGradientFill(GradientType.LINEAR, [26265, 24720], [1, 0], [0, 0xFF], mtx);
                _local_1.drawRect(0, 0, this.rowW, _local_2);
                _local_1.endFill();
            }
            else
            {
                if (this.hovered)
                {
                    mtx.createGradientBox(this.rowW, _local_2, 0, 0, 0);
                    _local_1.beginGradientFill(GradientType.LINEAR, [26265, 24720], [0.6, 0], [0, 0xFF], mtx);
                    _local_1.drawRect(0, 0, this.rowW, _local_2);
                    _local_1.endFill();
                };
            };
        }

        private function getCls(_arg_1:String):Class
        {
            if ((((_arg_1 == null) || (_arg_1.length == 0)) || (this.rootClass == null)))
            {
                return (null);
            };
            var _local_2:Class = (iconCache[_arg_1] as Class);
            if (_local_2 != null)
            {
                return (_local_2);
            };
            _local_2 = this.rootClass.world.getClass(_arg_1);
            if (_local_2 != null)
            {
                iconCache[_arg_1] = _local_2;
            };
            return (_local_2);
        }

        private function resolveLinkage(o:Object):String
        {
            var t:String;
            var s:String = "";
            try
            {
                t = String(o.sType).toLowerCase();
                if (t == "enhancement")
                {
                    s = this.rootClass.getIconBySlot(String(o.sES));
                }
                else
                {
                    if (((t == "serveruse") || (t == "clientuse")))
                    {
                        if ((((!(o.sFile == null)) && (String(o.sFile).length > 0)) && (!(this.getCls(String(o.sFile)) == null))))
                        {
                            s = String(o.sFile);
                        }
                        else
                        {
                            s = String(o.sIcon);
                        };
                    }
                    else
                    {
                        if ((((o.sIcon == null) || (o.sIcon == "")) || (o.sIcon == "none")))
                        {
                            s = (((!(o.sLink == null)) && (!(String(o.sLink).toLowerCase() == "none"))) ? "iidesign" : "iibag");
                        }
                        else
                        {
                            s = String(o.sIcon);
                        };
                    };
                };
            }
            catch(e:Error)
            {
                s = "";
            };
            return (s);
        }

        private function drawIcon():void
        {
            var d:DisplayObject;
            var aw:Number;
            var ah:Number;
            var dx:Number;
            var dy:Number;
            var bw:Number;
            var bh:Number;
            while (this.iconHolder.numChildren > 0)
            {
                this.iconHolder.removeChildAt(0);
            };
            var c:Class = this.getCls(this.linkage);
            if (c == null)
            {
                this.linkage = null;
                return;
            };
            try
            {
                d = (new (c)() as DisplayObject);
                if (d != null)
                {
                    this.iconHolder.addChild(d);
                    aw = 23;
                    ah = 19;
                    dx = 0;
                    dy = 0;
                    if (((!(this.item == null)) && (String(this.item.sType).toLowerCase() == "enhancement")))
                    {
                        dx = (((23 - 13) / 4) - 1);
                        dy = (((19 - 11) / 4) - 1);
                        aw = 13;
                        ah = 11;
                    };
                    bw = d.width;
                    bh = d.height;
                    if (bw > bh)
                    {
                        if (bw > 0)
                        {
                            d.scaleX = (d.scaleY = (aw / bw));
                        };
                    }
                    else
                    {
                        if (bh > 0)
                        {
                            d.scaleX = (d.scaleY = (ah / bh));
                        };
                    };
                    d.x = ((18 - (d.width / 2)) + dx);
                    d.y = (((LPFFrameInvAQ.ROW_H / 2) - (d.height / 2)) + dy);
                };
            }
            catch(e:Error)
            {
                while (iconHolder.numChildren > 0)
                {
                    iconHolder.removeChildAt(0);
                };
            };
        }

        private function fitCenter(_arg_1:DisplayObject, _arg_2:Number, _arg_3:Number, _arg_4:Number):void
        {
            var _local_5:Number = ((_arg_1.width > _arg_1.height) ? _arg_1.width : _arg_1.height);
            if (_local_5 > 0)
            {
                _arg_1.scaleX = (_arg_1.scaleY = (_arg_2 / _local_5));
            };
            centerAt(_arg_1, _arg_3, _arg_4);
        }

        private function setRingSize(_arg_1:Number):void
        {
            this.ring.width = _arg_1;
            this.ring.height = _arg_1;
            centerAt(this.ring, 18, (LPFFrameInvAQ.ROW_H / 2));
        }

        private function drawRing():void
        {
            var _local_5:Object;
            var _local_1:Object = this.item;
            var _local_2:String = ((_local_1.sType != null) ? String(_local_1.sType).toLowerCase() : "");
            var _local_3:String = ((_local_1.sES != null) ? String(_local_1.sES) : "");
            var _local_4:Number = ((_local_1.EnhLvl != null) ? Number(_local_1.EnhLvl) : 0);
            this.iconHolder.transform.colorTransform = IDENTITY_CT;
            if (this.ring != null)
            {
                this.ring.visible = true;
                this.setRingSize(25);
                if (this.ring.bg != null)
                {
                    this.ring.bg.transform.colorTransform = IDENTITY_CT;
                };
            };
            if (_local_2 == "enhancement")
            {
                this.iconHolder.transform.colorTransform = BLACKOUT_CT;
            }
            else
            {
                if (_local_4 > 0)
                {
                    if (this.ring != null)
                    {
                        this.setRingSize(19);
                    };
                }
                else
                {
                    if (this.ring != null)
                    {
                        this.ring.visible = false;
                    };
                    if (RING_COLOR_TYPES.indexOf(_local_3) > -1)
                    {
                        this.iconHolder.transform.colorTransform = GREYOUT_CT;
                    };
                };
            };
            if (RING_COLOR_TYPES.indexOf(_local_3) > -1)
            {
                if (this.rootClass.world.enhPatternTree == null)
                {
                    this.rootClass.world.initPatternTree();
                };
                _local_5 = null;
                if (_local_1.PatternID != null)
                {
                    _local_5 = this.rootClass.world.enhPatternTree[_local_1.PatternID];
                };
                if (_local_1.EnhPatternID != null)
                {
                    _local_5 = this.rootClass.world.enhPatternTree[_local_1.EnhPatternID];
                };
                if ((((!(_local_5 == null)) && (!(this.ring == null))) && (!(this.ring.bg == null))))
                {
                    this.ring.bg.transform.colorTransform = ((_local_5.hasOwnProperty("COLOR")) ? _local_5.COLOR : getCatCT(String(_local_5.sDesc)));
                };
            };
            if (this.silhouette)
            {
                this.iconHolder.transform.colorTransform = SILHOUETTE_CT;
            };
        }

        private function drawCheck():void
        {
            var c:Class;
            if (this.markCheck)
            {
                if (this.checkMC == null)
                {
                    c = this.getCls("iCheck");
                    if (c != null)
                    {
                        try
                        {
                            this.checkMC = (new (c)() as DisplayObject);
                        }
                        catch(e:Error)
                        {
                            checkMC = null;
                        };
                        if (this.checkMC != null)
                        {
                            addChild(this.checkMC);
                            this.fitCenter(this.checkMC, 10, 29, ((LPFFrameInvAQ.ROW_H / 2) + 9));
                        };
                    };
                };
                if (this.checkMC != null)
                {
                    this.checkMC.visible = true;
                };
            }
            else
            {
                if (this.checkMC != null)
                {
                    this.checkMC.visible = false;
                };
            };
        }

        private function drawLock():void
        {
            var c:Class;
            if (this.locked)
            {
                if (this.lockIcon == null)
                {
                    c = this.getCls("iLock");
                    if (c != null)
                    {
                        try
                        {
                            this.lockIcon = (new (c)() as DisplayObject);
                        }
                        catch(e:Error)
                        {
                            lockIcon = null;
                        };
                        if (this.lockIcon != null)
                        {
                            addChild(this.lockIcon);
                            this.fitCenter(this.lockIcon, 12, 7, ((LPFFrameInvAQ.ROW_H / 2) + 9));
                        };
                    };
                };
                if (this.lockIcon != null)
                {
                    this.lockIcon.visible = true;
                };
            }
            else
            {
                if (this.lockIcon != null)
                {
                    this.lockIcon.visible = false;
                };
            };
        }

        private function playerLevel():int
        {
            var _local_1:Object;
            try
            {
                _local_1 = this.rootClass.world.myAvatar;
                if (((!(_local_1.dataLeaf == null)) && (!(_local_1.dataLeaf.intLevel == null))))
                {
                    return (int(_local_1.dataLeaf.intLevel));
                };
                return (int(_local_1.objData.intLevel));
            }
            catch(e:Error)
            {
            };
            return (int.MAX_VALUE);
        }

        private function applyName(_arg_1:String, _arg_2:String):void
        {
            this.tfName.embedFonts = MailArt.embedded();
            setRuns(this.tfName, _arg_1, this.fmtName, _arg_2, this.fmtSuffix);
            MailArt.cover(this.tfName);
        }

        private function drawPrice(_arg_1:Number):void
        {
            this.tfPrice.visible = true;
            var _local_2:Boolean;
            if (this.priceText == "Free")
            {
                this.tfPrice.text = "Free";
                this.tfPrice.textColor = 0x7CFC00;
            }
            else
            {
                if (this.priceText == "Sold Out")
                {
                    this.tfPrice.text = "Sold Out";
                    this.tfPrice.textColor = 0x888888;
                }
                else
                {
                    if (this.priceCoins)
                    {
                        this.tfPrice.text = this.priceText;
                        this.tfPrice.textColor = 0xFFFFFF;
                        _local_2 = (!(this.acIcon == null));
                    }
                    else
                    {
                        setRuns(this.tfPrice, this.priceText, this.fmtPriceWhite, "g", this.fmtPriceGoldSuffix);
                    };
                };
            };
            this.tfPrice.x = Math.round(((_arg_1 - 6) - this.tfPrice.width));
            this.tfPrice.y = Math.round(((LPFFrameInvAQ.ROW_H - this.tfPrice.height) / 2));
            if (this.acIcon != null)
            {
                this.acClip.visible = _local_2;
                if (_local_2)
                {
                    this.placeAC(((this.tfPrice.x + (this.tfPrice.width / 2)) - (this.acIcon.width / 2)), LPFFrameInvAQ.ROW_H);
                };
            };
        }

        private function drawText():void
        {
            var _local_15:Number;
            var _local_16:int;
            var _local_17:int;
            var _local_18:int;
            var _local_19:int;
            var _local_1:Object = this.item;
            var _local_2:int = LPFFrameInvAQ.ROW_H;
            var _local_3:String = ((_local_1.sName != null) ? String(_local_1.sName) : "");
            var _local_4:uint = ((this.selected) ? 0xFFFFFF : 0xCCCCCC);
            if (int(_local_1.bUpg) == 1)
            {
                _local_4 = 16566089;
            };
            var _local_5:int = this.playerLevel();
            if (((int(_local_1.iLvl) > _local_5) || ((!(_local_1.EnhLvl == null)) && (int(_local_1.EnhLvl) > _local_5))))
            {
                _local_4 = 16729156;
            };
            var _local_6:* = (!(this.priceText == null));
            var _local_7:Boolean = ((this.limitedStock) && (!(_local_1.iQtyRemain == null)));
            var _local_8:* = "";
            if (_local_7)
            {
                _local_8 = (" x" + _local_1.iQtyRemain);
                this.fmtSuffix.color = 0xAA0000;
                if (Number(_local_1.iQtyRemain) <= 0)
                {
                    _local_4 = 0x666666;
                };
            }
            else
            {
                this.fmtSuffix.color = 0x999999;
                if (int(_local_1.iStk) > 1)
                {
                    _local_8 = (_local_8 + (" x" + _local_1.iQty));
                };
                if (((_local_1.sES == "ar") && (int(_local_1.EnhID) > 0)))
                {
                    _local_8 = (_local_8 + (", Rank " + this.rootClass.getRankFromPoints(int(_local_1.iQty))));
                };
            };
            if (this.silhouette)
            {
                _local_4 = SILHOUETTE_NAME;
            };
            this.fmtName.color = _local_4;
            var _local_9:Boolean = ((!(_local_1.EnhLvl == null)) && (int(_local_1.EnhLvl) > 0));
            var _local_10:int = ((_local_9) ? int(_local_1.EnhLvl) : int(_local_1.iLvl));
            var _local_11:* = (_local_10 > 0);
            var _local_12:Number = ((this.rowW - 8) - ((this.lvlLabel) ? lvlColW : lvlNumW));
            if (_local_11)
            {
                this.tfLvl.text = String(_local_10);
                this.tfLvl.textColor = ((_local_9) ? 52479 : 0xFFFFFF);
                this.tfLvl.x = ((this.rowW - 8) - this.tfLvl.width);
                this.tfLvl.y = Math.round(((_local_2 - this.tfLvl.height) / 2));
                this.tfLvlLabel.x = ((this.tfLvl.x - this.tfLvlLabel.width) + 1);
                this.tfLvlLabel.y = (((this.tfLvl.y + this.tfLvl.height) - this.tfLvlLabel.height) - 1);
                this.tfLvl.visible = true;
                this.tfLvlLabel.visible = this.lvlLabel;
            }
            else
            {
                this.tfLvl.visible = false;
                this.tfLvlLabel.visible = false;
            };
            var _local_13:Boolean = (((!(_local_6)) && (!(this.acIcon == null))) && (int(_local_1.bCoins) == 1));
            var _local_14:Number = ((this.acIcon != null) ? ((_local_12 - 6) - this.acIcon.width) : (_local_12 - 6));
            if (_local_6)
            {
                this.drawPrice(_local_12);
                _local_15 = ((this.tfPrice.x - 6) - 38);
            }
            else
            {
                this.tfPrice.visible = false;
                _local_15 = (((_local_13) ? (_local_14 - 4) : (_local_12 - 6)) - 38);
            };
            this.applyName(_local_3, _local_8);
            if (((this.tfName.textWidth > _local_15) && (_local_3.length > 0)))
            {
                _local_16 = 0;
                _local_17 = (_local_3.length - 1);
                _local_18 = 0;
                while (_local_16 <= _local_17)
                {
                    _local_19 = ((_local_16 + _local_17) >> 1);
                    this.applyName((_local_3.substr(0, _local_19) + "…"), _local_8);
                    if (this.tfName.textWidth <= _local_15)
                    {
                        _local_18 = _local_19;
                        _local_16 = (_local_19 + 1);
                    }
                    else
                    {
                        _local_17 = (_local_19 - 1);
                    };
                };
                this.applyName((_local_3.substr(0, _local_18) + "…"), _local_8);
            };
            this.tfName.y = Math.round(((_local_2 - this.tfName.height) / 2));
            if (((!(this.acIcon == null)) && (!(_local_6))))
            {
                this.acClip.visible = _local_13;
                if (_local_13)
                {
                    this.placeAC(_local_14, _local_2);
                };
            };
        }

        private function placeAC(_arg_1:Number, _arg_2:int):void
        {
            var _local_3:int = Math.ceil(this.acIcon.width);
            this.acClip.x = Math.round(_arg_1);
            this.acClip.y = 0;
            centerAt(this.acIcon, (_local_3 / 2), (_arg_2 / 2));
            this.acRect.setTo(0, 0, _local_3, (_arg_2 - 1));
            this.acClip.scrollRect = this.acRect;
        }


    }
}//package 

