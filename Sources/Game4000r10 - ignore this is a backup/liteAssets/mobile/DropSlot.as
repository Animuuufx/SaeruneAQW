// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.DropSlot

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.display.MovieClip;
    import flash.geom.Rectangle;
    import flash.display.BitmapData;
    import flash.text.TextField;
    import flash.display.Shape;
    import flash.display.Bitmap;
    import liteAssets.draw.detailedCheck;
    import flash.display.DisplayObject;
    import flash.display.DisplayObjectContainer;
    import flash.display.Graphics;
    import flash.geom.Matrix;
    import flash.display.*;
    import flash.geom.*;
    import liteAssets.draw.*;
    import flash.utils.*;
    import flash.filters.*;

    public class DropSlot extends Sprite 
    {

        public static const REF_X:Number = -1;
        public static const REF_Y:Number = -1;
        public static const REF_W:Number = 49.25;
        public static const REF_H:Number = 44.95;
        public static const ICON_W:int = 34;
        public static const ICON_H:int = 31;
        private static const NUM_GLOW:Array = [new GlowFilter(0, 1, 3, 3, 4, 2)];
        private static const PRESS_GLOW:Array = [new GlowFilter(16767083, 0.8, 10, 10, 2, 2)];
        private static const SEL_GLOW:Array = [new GlowFilter(16767083, 0.9, 8, 8, 2, 2)];
        private static var src:MovieClip;
        private static var srcTried:Boolean = false;
        private static var checkVis:Rectangle;

        public var item:Object;
        public var key:String;
        private var sw:int;
        private var sh:int;
        private var face:Sprite;
        private var bmd:BitmapData;
        private var badge:Sprite;
        private var badgeTf:TextField;
        private var painted:String;
        private var qty:int = -1;
        private var _pressed:Boolean = false;
        private var _selected:Boolean = false;
        private var _owned:Boolean = false;
        private var check:Sprite;

        public function DropSlot(_arg_1:int)
        {
            this.sw = _arg_1;
            this.sh = Math.round(((_arg_1 * REF_H) / REF_W));
            mouseChildren = false;
            var _local_2:Shape = new Shape();
            _local_2.graphics.beginFill(0, 0);
            _local_2.graphics.drawRect(0, 0, this.sw, this.sh);
            _local_2.graphics.endFill();
            addChild(_local_2);
            this.face = new Sprite();
            this.face.x = (this.sw / 2);
            this.face.y = (this.sh / 2);
            this.bmd = new BitmapData(this.sw, this.sh, true, 0);
            var _local_3:Bitmap = new Bitmap(this.bmd, "auto", true);
            _local_3.x = (-(this.sw) / 2);
            _local_3.y = (-(this.sh) / 2);
            this.face.addChild(_local_3);
            addChild(this.face);
            this.badge = new Sprite();
            this.badge.mouseEnabled = false;
            this.badge.mouseChildren = false;
            this.badgeTf = MailArt.tf(11, 0xFFFFFF, true);
            this.badgeTf.filters = NUM_GLOW;
            this.badge.addChild(this.badgeTf);
            this.badge.visible = false;
            this.face.addChild(this.badge);
        }

        public static function slotH(_arg_1:int):int
        {
            return (Math.round(((_arg_1 * REF_H) / REF_W)));
        }

        public static function nameColor(_arg_1:Object):uint
        {
            return (((!(_arg_1 == null)) && (int(_arg_1.bUpg) == 1)) ? 16566089 : 0xFFFFFF);
        }

        public static function checkMark(_arg_1:Number):Sprite
        {
            var _local_2:Sprite;
            var _local_3:detailedCheck;
            var _local_4:Rectangle;
            _local_2 = new Sprite();
            _local_2.mouseEnabled = false;
            _local_2.mouseChildren = false;
            try
            {
                _local_3 = new detailedCheck();
                _local_4 = visibleRect(_local_3);
                if (_local_4.height <= 0)
                {
                    return (_local_2);
                };
                _local_3.scaleX = (_local_3.scaleY = (_arg_1 / _local_4.height));
                _local_3.x = (-(_local_4.right) * _local_3.scaleX);
                _local_3.y = (-(_local_4.y) * _local_3.scaleY);
                _local_2.addChild(_local_3);
            }
            catch(e:Error)
            {
            };
            return (_local_2);
        }

        private static function visibleRect(_arg_1:DisplayObject):Rectangle
        {
            if (checkVis != null)
            {
                return (checkVis);
            };
            var _local_2:Rectangle = _arg_1.getBounds(_arg_1);
            if (((_local_2.width <= 0) || (_local_2.height <= 0)))
            {
                return (_local_2);
            };
            var _local_3:Number = 4;
            var _local_4:BitmapData = new BitmapData((Math.ceil((_local_2.width * _local_3)) + 2), (Math.ceil((_local_2.height * _local_3)) + 2), true, 0);
            _local_4.draw(_arg_1, new Matrix(_local_3, 0, 0, _local_3, (-(_local_2.x) * _local_3), (-(_local_2.y) * _local_3)));
            var _local_5:Rectangle = _local_4.getColorBoundsRect(0xFF00, 0, false);
            _local_4.dispose();
            if (!_local_5.isEmpty())
            {
                _local_5.inflate(_local_3, _local_3);
            };
            checkVis = ((_local_5.isEmpty()) ? _local_2 : new Rectangle((_local_2.x + (_local_5.x / _local_3)), (_local_2.y + (_local_5.y / _local_3)), (_local_5.width / _local_3), (_local_5.height / _local_3)));
            return (checkVis);
        }

        public static function isOwned(_arg_1:MovieClip, _arg_2:Object):Boolean
        {
            var _local_3:int;
            var _local_4:Object;
            var _local_5:Object;
            if (((_arg_1 == null) || (_arg_2 == null)))
            {
                return (false);
            };
            try
            {
                _local_3 = int(_arg_2.ItemID);
                _local_4 = ((int(_arg_2.bHouse) == 1) ? _arg_1.world.myAvatar.houseitems : _arg_1.world.myAvatar.items);
                for each (_local_5 in _local_4)
                {
                    if (((!(_local_5 == null)) && (int(_local_5.ItemID) == _local_3)))
                    {
                        return (true);
                    };
                };
                return (_arg_1.world.bankinfo.isItemInBank(_local_3) == true);
            }
            catch(e:Error)
            {
            };
            return (false);
        }

        private static function fitIcon(_arg_1:DisplayObject, _arg_2:Number, _arg_3:Number, _arg_4:Number, _arg_5:Number):void
        {
            var _local_6:Number = _arg_1.width;
            var _local_7:Number = _arg_1.height;
            if (((_local_6 > 0) && (_local_7 > 0)))
            {
                _arg_1.scaleX = (_arg_1.scaleY = ((_local_6 > _local_7) ? (_arg_2 / _local_6) : (_arg_3 / _local_7)));
            };
            _arg_1.x = (_arg_4 - (_arg_1.width / 2));
            _arg_1.y = (_arg_5 - (_arg_1.height / 2));
        }

        private static function slotArt():MovieClip
        {
            var cls:Class;
            var s:MovieClip;
            var bg:MovieClip;
            var q:DisplayObject;
            var cnt:DisplayObjectContainer;
            if (((!(src == null)) || (srcTried)))
            {
                return (src);
            };
            srcTried = true;
            try
            {
                cls = (getDefinitionByName("ib2") as Class);
                s = ((cls != null) ? (new (cls)() as MovieClip) : null);
                if (s == null)
                {
                    return (null);
                };
                s.stop();
                bg = (s.getChildByName("bg") as MovieClip);
                if (bg != null)
                {
                    bg.gotoAndStop(1);
                };
                q = s.getChildByName("tQty");
                if (q != null)
                {
                    q.visible = false;
                };
                cnt = (s.getChildByName("cnt") as DisplayObjectContainer);
                while (((!(cnt == null)) && (cnt.numChildren > 0)))
                {
                    cnt.removeChildAt(0);
                };
                src = s;
            }
            catch(e:Error)
            {
                src = null;
            };
            return (src);
        }

        public static function icon(g:MovieClip, o:Object):DisplayObject
        {
            if (o == null)
            {
                return (null);
            };
            var link:String;
            try
            {
                if (String(o.sType).toLowerCase() == "enhancement")
                {
                    link = String(g.getIconBySlot(o.sES));
                };
            }
            catch(e:Error)
            {
                link = null;
            };
            if (((link == null) || (link.length == 0)))
            {
                link = MailArt.itemLinkage(o);
            };
            var d:DisplayObject = MailArt.icon(g, link);
            if ((((d == null) && (!(o.sIcon == null))) && (!(String(o.sIcon) == link))))
            {
                d = MailArt.icon(g, String(o.sIcon));
            };
            if (d == null)
            {
                d = MailArt.icon(g, "iibag");
            };
            return (d);
        }


        public function get slotW():int
        {
            return (this.sw);
        }

        public function get slotH():int
        {
            return (this.sh);
        }

        public function show(_arg_1:Object, _arg_2:int, _arg_3:MovieClip):void
        {
            this.item = _arg_1;
            var _local_4:String = ((_arg_1 != null) ? ((((String(_arg_1.ItemID) + "|") + String(_arg_1.sIcon)) + "|") + String(_arg_1.sFile)) : "");
            if (_local_4 != this.painted)
            {
                this.painted = _local_4;
                this.paint(_arg_3);
            };
            if (_arg_2 != this.qty)
            {
                this.qty = _arg_2;
                this.drawBadge();
            };
        }

        public function reset():void
        {
            this.item = null;
            this.key = null;
            this.painted = null;
            this.qty = -1;
            this.pressed = false;
            this.selected = false;
            this.owned = false;
        }

        public function set pressed(_arg_1:Boolean):void
        {
            if (_arg_1 == this._pressed)
            {
                return;
            };
            this._pressed = _arg_1;
            this.face.scaleX = (this.face.scaleY = ((_arg_1) ? 0.92 : 1));
            this.applyGlow();
        }

        public function set selected(_arg_1:Boolean):void
        {
            if (_arg_1 == this._selected)
            {
                return;
            };
            this._selected = _arg_1;
            this.applyGlow();
        }

        public function set owned(_arg_1:Boolean):void
        {
            if (_arg_1 == this._owned)
            {
                return;
            };
            this._owned = _arg_1;
            if (((_arg_1) && (this.check == null)))
            {
                this.check = checkMark(Math.round((this.sh * 0.45)));
                this.check.x = Math.round(((this.sw / 2) - 1));
                this.check.y = Math.round(((-(this.sh) / 2) + 1));
                this.face.addChild(this.check);
            };
            if (this.check != null)
            {
                this.check.visible = _arg_1;
            };
        }

        public function dispose():void
        {
            if (this.bmd != null)
            {
                this.bmd.dispose();
            };
            this.bmd = null;
            this.item = null;
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        private function applyGlow():void
        {
            this.face.filters = ((this._pressed) ? PRESS_GLOW : ((this._selected) ? SEL_GLOW : null));
        }

        private function drawBadge():void
        {
            var _local_1:Graphics = this.badge.graphics;
            _local_1.clear();
            this.badge.visible = (this.qty > 1);
            if (!this.badge.visible)
            {
                return;
            };
            this.badgeTf.text = ("x" + this.qty);
            var _local_2:int = 14;
            var _local_3:int = Math.max(16, (Math.ceil(this.badgeTf.textWidth) + 8));
            _local_1.lineStyle(1, MailArt.TRIM, 1, true);
            _local_1.beginFill(0x111111, 0.9);
            _local_1.drawRoundRect(0, 0, _local_3, _local_2, _local_2, _local_2);
            _local_1.endFill();
            this.badgeTf.x = Math.round(((_local_3 - this.badgeTf.width) / 2));
            this.badgeTf.y = Math.round(((_local_2 - this.badgeTf.height) / 2));
            this.badge.x = Math.round((((this.sw / 2) - _local_3) - 2));
            this.badge.y = Math.round((((this.sh / 2) - _local_2) - 2));
        }

        private function paint(_arg_1:MovieClip):void
        {
            var _local_6:Shape;
            var _local_7:Sprite;
            var _local_8:Number;
            var _local_9:Matrix;
            var _local_10:Number;
            var _local_11:Number;
            if (this.bmd == null)
            {
                return;
            };
            this.bmd.fillRect(this.bmd.rect, 0);
            var _local_2:MovieClip = slotArt();
            var _local_3:DisplayObject = icon(_arg_1, this.item);
            if (_local_2 == null)
            {
                _local_6 = new Shape();
                NativeArt.menuFace(_local_6.graphics, this.sw, this.sh, false);
                this.bmd.drawWithQuality(_local_6, null, null, null, null, true, StageQuality.HIGH);
                if (_local_3 != null)
                {
                    _local_7 = new Sprite();
                    _local_7.addChild(_local_3);
                    fitIcon(_local_3, ((this.sw * ICON_W) / REF_W), ((this.sh * ICON_H) / REF_H), (this.sw / 2), (this.sh / 2));
                    this.bmd.drawWithQuality(_local_7, null, null, null, null, true, StageQuality.HIGH);
                };
                return;
            };
            var _local_4:DisplayObjectContainer = (_local_2.getChildByName("cnt") as DisplayObjectContainer);
            var _local_5:DisplayObject = _local_2.getChildByName("bg");
            try
            {
                if (((!(_local_4 == null)) && (!(_local_3 == null))))
                {
                    _local_4.addChild(_local_3);
                    _local_10 = ((_local_5 != null) ? _local_5.width : REF_W);
                    _local_11 = ((_local_5 != null) ? _local_5.height : REF_H);
                    fitIcon(_local_3, ICON_W, ICON_H, (_local_10 / 2), (_local_11 / 2));
                };
                _local_8 = Math.min((this.sw / REF_W), (this.sh / REF_H));
                _local_9 = new Matrix(_local_8, 0, 0, _local_8, (((this.sw - (REF_W * _local_8)) / 2) - (REF_X * _local_8)), (((this.sh - (REF_H * _local_8)) / 2) - (REF_Y * _local_8)));
                this.bmd.drawWithQuality(_local_2, _local_9, null, null, null, true, StageQuality.HIGH);
            }
            catch(e:Error)
            {
            };
            if (((!(_local_3 == null)) && (!(_local_3.parent == null))))
            {
                _local_3.parent.removeChild(_local_3);
            };
        }


    }
}//package liteAssets.mobile

