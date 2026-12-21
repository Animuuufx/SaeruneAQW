// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFListFooter

package 
{
    import flash.display.Sprite;
    import flash.geom.Matrix;
    import flash.display.MovieClip;
    import flash.display.DisplayObject;
    import flash.geom.Rectangle;
    import flash.text.TextField;
    import flash.text.TextFormat;
    import flash.display.Graphics;
    import flash.display.BitmapData;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.draw.*;
    import flash.utils.*;

    public class LPFListFooter extends Sprite 
    {

        public static const PILL_H:int = 26;
        public static const HEIGHT:int = 70;
        private static const EMPTY:Array = [];
        private static const FILL_MTX:Matrix = new Matrix();
        private static var goldIconClass:Class;
        private static var coinsIconClass:Class;
        private static var iconsChecked:Boolean = false;

        private var rootClass:MovieClip;
        private var w:int;
        private var pillW:int;
        private var onPlus:Function;
        private var goldIcon:DisplayObject;
        private var coinsIcon:DisplayObject;
        private var goldCR:Rectangle;
        private var coinsCR:Rectangle;
        private var tfGold:TextField;
        private var tfCoins:TextField;
        private var tfItemSlots:TextField;
        private var tfMiscSlots:TextField;
        private var tfSep:TextField;
        private var btnPlus:Sprite;
        private var fmtWhite:TextFormat = MailArt.fmt(12, 0xFFFFFF, true);
        private var fmtGold:TextFormat = MailArt.fmt(12, 0xE0B300, true);
        private var fmtRed:TextFormat = MailArt.fmt(12, 16729156, true);
        private var fmtLabel:TextFormat = MailArt.fmt(12, 0x999999, false);
        private var lastCR:Rectangle;

        public function LPFListFooter(_arg_1:MovieClip, _arg_2:int, _arg_3:Function)
        {
            var _local_7:TextField;
            super();
            this.rootClass = _arg_1;
            this.w = _arg_2;
            this.pillW = int(((this.w - 6) / 2));
            this.onPlus = _arg_3;
            loadIconClasses();
            var _local_4:Sprite = this.buildPill(0, goldIconClass, 20);
            this.goldIcon = ((_local_4.numChildren > 0) ? _local_4.getChildAt(0) : null);
            this.goldCR = this.lastCR;
            this.tfGold = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            _local_4.addChild(this.tfGold);
            var _local_5:Sprite = this.buildPill((this.pillW + 6), coinsIconClass, 16);
            this.coinsIcon = ((_local_5.numChildren > 0) ? _local_5.getChildAt(0) : null);
            this.coinsCR = this.lastCR;
            this.tfCoins = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            _local_5.addChild(this.tfCoins);
            this.btnPlus = new Sprite();
            var _local_6:Graphics = this.btnPlus.graphics;
            _local_6.lineStyle(1, 0xBBBBBB, 1, true);
            _local_6.beginFill(0x2A2A2A);
            _local_6.drawCircle(10, 10, 10);
            _local_6.endFill();
            _local_7 = LPFElementInvAQRow.makeTF(14, 0xFFFFFF, true);
            _local_7.text = "+";
            _local_7.x = Math.round(((20 - _local_7.width) / 2));
            _local_7.y = Math.round(((20 - _local_7.height) / 2));
            this.btnPlus.addChild(_local_7);
            this.btnPlus.buttonMode = true;
            this.btnPlus.mouseChildren = false;
            this.btnPlus.addEventListener(MouseEvent.CLICK, this.onPlusClick, false, 0, true);
            addChild(this.btnPlus);
            this.tfItemSlots = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            addChild(this.tfItemSlots);
            this.tfMiscSlots = LPFElementInvAQRow.makeTF(12, 0xFFFFFF, true);
            addChild(this.tfMiscSlots);
            this.tfSep = makeSeparator();
            addChild(this.tfSep);
        }

        public static function makeSeparator():TextField
        {
            var _local_1:TextField = LPFElementInvAQRow.makeTF(12, 0x555555, true);
            _local_1.text = "|";
            return (_local_1);
        }

        public static function layoutSlotLine(_arg_1:DisplayObject, _arg_2:Boolean, _arg_3:TextField, _arg_4:TextField, _arg_5:TextField, _arg_6:Number, _arg_7:Number, _arg_8:Number):void
        {
            var _local_10:Number;
            var _local_11:Boolean;
            var _local_17:Number;
            var _local_9:Number = 8;
            _local_10 = 6;
            _local_11 = ((!(_arg_5 == null)) && (_arg_5.visible));
            if (_arg_4 != null)
            {
                _arg_4.visible = _local_11;
            };
            _arg_3.scaleX = (_arg_3.scaleY = 1);
            if (_local_11)
            {
                _arg_5.scaleX = (_arg_5.scaleY = 1);
            };
            var _local_12:Number = ((_arg_2) ? (20 + _local_9) : 0);
            var _local_13:Number = (_local_12 + ((_local_11) ? ((_local_10 * 2) + _arg_4.width) : 0));
            var _local_14:Number = (_arg_3.width + ((_local_11) ? _arg_5.width : 0));
            var _local_15:Number = (_arg_7 - 8);
            if ((((_local_13 + _local_14) > _local_15) && (_local_14 > 0)))
            {
                _local_17 = Math.max(0.75, ((_local_15 - _local_13) / _local_14));
                _arg_3.scaleX = (_arg_3.scaleY = _local_17);
                if (_local_11)
                {
                    _arg_5.scaleX = (_arg_5.scaleY = _local_17);
                };
                _local_14 = (_arg_3.width + ((_local_11) ? _arg_5.width : 0));
            };
            var _local_16:Number = Math.round((_arg_6 + (((_arg_7 - _local_13) - _local_14) / 2)));
            if (_arg_1 != null)
            {
                _arg_1.visible = _arg_2;
                _arg_1.x = _local_16;
                _arg_1.y = _arg_8;
            };
            if (_arg_2)
            {
                _local_16 = (_local_16 + (20 + _local_9));
            };
            _arg_3.x = _local_16;
            _arg_3.y = Math.round((_arg_8 + ((20 - _arg_3.height) / 2)));
            if (_local_11)
            {
                _local_16 = (_local_16 + (_arg_3.width + _local_10));
                _arg_4.x = _local_16;
                _arg_4.y = Math.round((_arg_8 + ((20 - _arg_4.height) / 2)));
                _local_16 = (_local_16 + (_arg_4.width + _local_10));
                _arg_5.x = _local_16;
                _arg_5.y = _arg_3.y;
            };
        }

        private static function loadIconClasses():void
        {
            if (iconsChecked)
            {
                return;
            };
            iconsChecked = true;
            try
            {
                goldIconClass = (getDefinitionByName("LPFIconGold") as Class);
            }
            catch(e:Error)
            {
                goldIconClass = null;
            };
            try
            {
                coinsIconClass = (getDefinitionByName("LPFIconCoins") as Class);
            }
            catch(e2:Error)
            {
                coinsIconClass = null;
            };
        }

        private static function fitIcon(_arg_1:DisplayObject, _arg_2:Number):Rectangle
        {
            var _local_6:BitmapData;
            var _local_7:Rectangle;
            var _local_3:Rectangle = _arg_1.getBounds(_arg_1);
            var _local_4:Rectangle = _local_3.clone();
            if (((((_local_3.width >= 1) && (_local_3.height >= 1)) && (_local_3.width < 2000)) && (_local_3.height < 2000)))
            {
                _local_6 = new BitmapData((Math.ceil(_local_3.width) + 2), (Math.ceil(_local_3.height) + 2), true, 0);
                try
                {
                    _local_6.draw(_arg_1, new Matrix(1, 0, 0, 1, (1 - _local_3.x), (1 - _local_3.y)));
                    _local_6.threshold(_local_6, _local_6.rect, new Point(0, 0), "<", 0x80000000, 0, 0xFF000000, true);
                    _local_7 = _local_6.getColorBoundsRect(0xFF000000, 0, false);
                    if (((_local_7.width > 0) && (_local_7.height > 0)))
                    {
                        _local_4 = new Rectangle(((_local_7.x + _local_3.x) - 1), ((_local_7.y + _local_3.y) - 1), _local_7.width, _local_7.height);
                    };
                }
                catch(e:Error)
                {
                };
                _local_6.dispose();
            };
            var _local_5:Number = ((_local_4.height > 0) ? (_arg_2 / _local_4.height) : 1);
            if ((_local_4.width * _local_5) > (_arg_2 * 1.6))
            {
                _local_5 = ((_arg_2 * 1.6) / _local_4.width);
            };
            _arg_1.scaleX = (_arg_1.scaleY = _local_5);
            return (_local_4);
        }


        public function destroy():void
        {
            this.btnPlus.removeEventListener(MouseEvent.CLICK, this.onPlusClick);
            this.onPlus = null;
            this.rootClass = null;
        }

        public function drawPills():void
        {
            var _local_1:Object = this.objData();
            if (_local_1 == null)
            {
                return;
            };
            LPFElementInvAQRow.setRuns(this.tfGold, this.rootClass.strNumWithCommas(int(_local_1.intGold)), this.fmtWhite, "g", this.fmtGold);
            this.placeContent(this.goldIcon, this.goldCR, this.tfGold);
            this.tfCoins.text = this.rootClass.strNumWithCommas(int(_local_1.intCoins));
            this.placeContent(this.coinsIcon, this.coinsCR, this.tfCoins);
        }

        public function drawSlots():void
        {
            var _local_1:Object = this.objData();
            if (_local_1 == null)
            {
                return;
            };
            var _local_2:Array = ((this.rootClass.world.myAvatar.items != null) ? this.rootClass.world.myAvatar.items : EMPTY);
            var _local_3:int = InvCat.countBag(_local_2);
            var _local_4:int = int(_local_1.iBagSlots);
            var _local_5:int = InvCat.countMisc(_local_2);
            LPFElementInvAQRow.setRuns(this.tfItemSlots, ((_local_3 + " / ") + _local_4), ((_local_3 >= _local_4) ? this.fmtRed : this.fmtWhite), " Item spaces", this.fmtLabel);
            LPFElementInvAQRow.setRuns(this.tfMiscSlots, ((_local_5 + " / ") + _local_4), ((_local_5 >= _local_4) ? this.fmtRed : this.fmtWhite), " Misc spaces", this.fmtLabel);
            layoutSlotLine(this.btnPlus, true, this.tfItemSlots, this.tfSep, this.tfMiscSlots, 0, this.w, (PILL_H + 6));
        }

        private function objData():Object
        {
            if ((((this.rootClass == null) || (this.rootClass.world == null)) || (this.rootClass.world.myAvatar == null)))
            {
                return (null);
            };
            return (this.rootClass.world.myAvatar.objData);
        }

        private function onPlusClick(_arg_1:MouseEvent):void
        {
            if (this.onPlus != null)
            {
                this.onPlus();
            };
        }

        private function buildPill(px:Number, iconCls:Class, iconH:Number):Sprite
        {
            var icon:DisplayObject;
            var pill:Sprite = new Sprite();
            pill.x = px;
            FILL_MTX.createGradientBox(this.pillW, PILL_H, (Math.PI / 2), 0, 0);
            var g:Graphics = pill.graphics;
            g.lineStyle(1, 0x3A3A3A, 1, true);
            g.beginGradientFill(GradientType.LINEAR, [0x1B1B1B, 986895], [1, 1], [0, 0xFF], FILL_MTX);
            g.drawRoundRect(0, 0, this.pillW, PILL_H, PILL_H, PILL_H);
            g.endFill();
            this.lastCR = null;
            if (iconCls != null)
            {
                icon = null;
                try
                {
                    icon = (new (iconCls)() as DisplayObject);
                }
                catch(e:Error)
                {
                    icon = null;
                };
                if (icon != null)
                {
                    this.lastCR = fitIcon(icon, iconH);
                    pill.addChild(icon);
                };
            };
            addChild(pill);
            return (pill);
        }

        private function placeContent(_arg_1:DisplayObject, _arg_2:Rectangle, _arg_3:TextField):void
        {
            var _local_4:Number = 6;
            var _local_5:Number = (((!(_arg_1 == null)) && (!(_arg_2 == null))) ? (_arg_2.width * _arg_1.scaleX) : 0);
            _arg_3.scaleX = (_arg_3.scaleY = 1);
            var _local_6:Number = (((this.pillW - 16) - _local_5) - ((_arg_1 != null) ? _local_4 : 0));
            if (((_arg_3.width > _local_6) && (_arg_3.width > 0)))
            {
                _arg_3.scaleX = (_arg_3.scaleY = Math.max(0.7, (_local_6 / _arg_3.width)));
            };
            var _local_7:Number = ((_local_5 + ((_arg_1 != null) ? _local_4 : 0)) + _arg_3.width);
            var _local_8:Number = Math.round(((this.pillW - _local_7) / 2));
            if (((!(_arg_1 == null)) && (!(_arg_2 == null))))
            {
                _arg_1.x = Math.round((_local_8 - (_arg_2.x * _arg_1.scaleX)));
                _arg_1.y = Math.round(((PILL_H / 2) - ((_arg_2.y + (_arg_2.height / 2)) * _arg_1.scaleY)));
                _arg_3.x = Math.round(((_local_8 + _local_5) + _local_4));
            }
            else
            {
                _arg_3.x = _local_8;
            };
            _arg_3.y = Math.round(((PILL_H - _arg_3.height) / 2));
        }


    }
}//package 

