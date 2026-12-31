// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.Trackpad

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.filters.DropShadowFilter;
    import flash.filters.GlowFilter;
    import flash.display.BitmapData;
    import flash.geom.Rectangle;
    import flash.display.DisplayObject;
    import flash.display.MovieClip;
    import flash.display.Shape;
    import flash.geom.Matrix;
    import flash.display.Graphics;
    import flash.display.DisplayObjectContainer;
    import flash.display.SimpleButton;
    import flash.text.TextField;
    import flash.events.Event;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.draw.*;
    import flash.utils.*;
    import flash.filters.*;

    public class Trackpad extends Sprite 
    {

        public static const PAD:String = "pad";
        public static const STRIP:String = "strip";
        public static const LEFT:String = "left";
        public static const RIGHT:String = "right";
        public static const HOLD:String = "hold";
        public static const CLOSE:String = "close";
        public static const GRIP:String = "grip";
        public static const FRAME:String = "frame";
        public static const MIN:String = "min";
        private static const TITLE:String = "Mouse";
        private static const MAX_W:int = 960;
        private static const MAX_H:int = 482;
        private static const SIDE:int = 16;
        private static const TOP:int = 44;
        private static const BOT:int = 16;
        private static const X_W:int = 36;
        private static const WELL_R:int = 12;
        private static const BASE:int = 44;
        private static const EDGE:uint = 13145646;
        private static const LIT_EDGE:uint = 16767083;
        private static const CHEVRON:uint = 0xE0B300;
        private static const INK:uint = 2759178;
        private static const INSET:DropShadowFilter = new DropShadowFilter(2, 90, 0, 0.5, 4, 4, 1, 1, true);
        private static const LIT:GlowFilter = new GlowFilter(16767083, 0.4, 14, 14, 2, 2, true);
        private static const SHADOW:DropShadowFilter = new DropShadowFilter(2, 90, 0, 0.5, 4, 4, 1, 2);
        private static const SEL_GLOW:GlowFilter = new GlowFilter(16767083, 0.9, 10, 10, 2, 2);
        private static const OUTLINE:GlowFilter = new GlowFilter(0, 1, 3, 3, 10, 1);
        private static const GLYPH_OUTLINE:GlowFilter = new GlowFilter(0, 1, 3, 3, 8, 2);
        private static const ARROW:Array = [0, 0, 0, 16.5, 4.2, 12.6, 7.2, 18.6, 9.6, 17.5, 6.7, 11.6, 11.8, 11.6];
        private static const MIN_GAP:int = 3;
        private static const ANIM_MS:int = 120;
        private static var grabbed:Boolean = false;
        private static var frameArt:BitmapData;
        private static var bgArt:BitmapData;
        private static var frameIn:Array = [];
        private static var bgIn:Array = [];
        private static var upArt:BitmapData;
        private static var downArt:BitmapData;
        private static var upR:Rectangle;
        private static var downR:Rectangle;
        private static var glyphR:Rectangle;

        private var pw:int;
        private var ph:int;
        private var padS:Sprite;
        private var stripS:Sprite;
        private var titleBar:Sprite;
        private var closeObj:DisplayObject;
        private var padW:int;
        private var padH:int;
        private var stripW:int;
        private var stripH:int;
        private var parts:Array = [];
        private var btns:Array = [];
        private var faces:Array = [];
        private var bodies:Array = [];
        private var glyphs:Array = [];
        private var pressed:String;
        private var holdOn:Boolean = false;
        private var padOn:Boolean = false;
        private var stripOn:Boolean = false;
        private var nbg:MovieClip;
        private var fbS:Shape;
        private var pill:Sprite;
        private var pillBg:Shape;
        private var pillFr:Shape;
        private var bodyS:Sprite;
        private var closeR:Rectangle;
        private var minBtn:Sprite;
        private var minFace:Shape;
        private var minGlyph:Shape;
        private var minR:Rectangle;
        private var minG:Rectangle;
        private var mini:Boolean = false;
        private var curH:Number = 0;
        private var fromH:Number = 0;
        private var animT0:int = 0;

        public function Trackpad(_arg_1:Number)
        {
            tabEnabled = false;
            tabChildren = false;
            var _local_2:int = Math.max(6, Math.round((1.4 * _arg_1)));
            var _local_3:int = Mobile.touchPx(9);
            this.stripW = Mobile.touchPx(10);
            this.padW = Math.min(Math.max(230, Math.round((52 * _arg_1))), (((MAX_W - (SIDE * 2)) - _local_2) - this.stripW));
            this.padH = Math.min(Math.max(150, Math.round((34 * _arg_1))), ((((MAX_H - TOP) - _local_2) - _local_3) - BOT));
            this.stripH = this.padH;
            this.pw = ((((SIDE * 2) + this.padW) + _local_2) + this.stripW);
            this.ph = ((((TOP + this.padH) + _local_2) + _local_3) + BOT);
            this.curH = this.ph;
            this.buildChrome();
            this.titleBar = new Sprite();
            this.titleBar.graphics.beginFill(0, 0);
            this.titleBar.graphics.drawRect(0, 0, (this.pw - X_W), (TOP - 4));
            this.titleBar.graphics.endFill();
            addChild(this.titleBar);
            this.bodyS = new Sprite();
            addChild(this.bodyS);
            this.padS = this.surface(SIDE, TOP);
            this.stripS = this.surface(((SIDE + this.padW) + _local_2), TOP);
            this.drawPad();
            this.drawStrip();
            var _local_4:int = ((TOP + this.padH) + _local_2);
            var _local_5:int = ((this.padW + _local_2) + this.stripW);
            var _local_6:int = int(Math.floor(((_local_5 - (_local_2 * 2)) / 3)));
            var _local_7:int = ((_local_5 - (_local_2 * 2)) - (_local_6 * 2));
            this.makeBtn(LEFT, "Left", SIDE, _local_4, _local_6, _local_3);
            this.makeBtn(HOLD, "Hold", ((SIDE + _local_6) + _local_2), _local_4, _local_7, _local_3);
            this.makeBtn(RIGHT, "Right", ((((SIDE + _local_6) + _local_2) + _local_7) + _local_2), _local_4, _local_6, _local_3);
            this.buildMin();
        }

        private static function plain(_arg_1:Graphics, _arg_2:Number, _arg_3:Number):void
        {
            var _local_4:Matrix = new Matrix();
            _local_4.createGradientBox(_arg_2, _arg_3, (Math.PI / 2), 0, 0);
            _arg_1.lineStyle(2, MailArt.TRIM, 1, true);
            _arg_1.beginGradientFill(GradientType.LINEAR, [0x222222, 0x141414], [1, 1], [0, 0xFF], _local_4);
            _arg_1.drawRoundRect(0, 0, _arg_2, _arg_3, 12, 12);
            _arg_1.endFill();
        }

        private static function grabArt(bg:MovieClip):void
        {
            if (grabbed)
            {
                return;
            };
            grabbed = true;
            try
            {
                frameArt = sliced((bg.frame as DisplayObjectContainer), frameIn);
            }
            catch(e:Error)
            {
                frameArt = null;
            };
            try
            {
                bgArt = sliced((bg.bg as DisplayObjectContainer), bgIn);
            }
            catch(e2:Error)
            {
                bgArt = null;
            };
            try
            {
                grabClose((bg.btnClose as SimpleButton));
            }
            catch(e3:Error)
            {
            };
        }

        private static function sliced(_arg_1:DisplayObjectContainer, _arg_2:Array):BitmapData
        {
            if (((_arg_1 == null) || (!(_arg_1.numChildren == 1))))
            {
                return (null);
            };
            var _local_3:Rectangle = _arg_1.scale9Grid;
            if (_local_3 == null)
            {
                return (null);
            };
            var _local_4:DisplayObject = _arg_1.getChildAt(0);
            var _local_5:Rectangle = _local_4.getBounds(_arg_1);
            var _local_6:Number = (_local_3.left - _local_5.left);
            var _local_7:Number = (_local_3.top - _local_5.top);
            var _local_8:Number = (_local_5.right - _local_3.right);
            var _local_9:Number = (_local_5.bottom - _local_3.bottom);
            if (((((_local_6 < 0) || (_local_7 < 0)) || (_local_8 < 0)) || (_local_9 < 0)))
            {
                return (null);
            };
            var _local_10:Matrix = _local_4.transform.matrix;
            _local_10.translate(-(_local_5.x), -(_local_5.y));
            _local_10.scale(NativeArt.K, NativeArt.K);
            var _local_11:BitmapData = snap(_local_4, _local_10, _local_5.width, _local_5.height);
            if (_local_11 != null)
            {
                _arg_2.length = 0;
                _arg_2.push(_local_6, _local_7, _local_8, _local_9);
            };
            return (_local_11);
        }

        private static function grabClose(_arg_1:SimpleButton):void
        {
            if (_arg_1 == null)
            {
                return;
            };
            var _local_2:DisplayObject = _arg_1.upState;
            var _local_3:DisplayObject = glyphOf(_local_2);
            if (_local_3 == null)
            {
                return;
            };
            var _local_4:Rectangle = _local_2.getBounds(_local_2);
            var _local_5:Rectangle = _local_3.getBounds(_local_2);
            if (((_local_5.width >= (_local_4.width * 0.8)) || (_local_5.height >= (_local_4.height * 0.8))))
            {
                return;
            };
            var _local_6:BitmapData = noGlyph(_local_2, _local_3, _local_4);
            if (_local_6 == null)
            {
                return;
            };
            upArt = _local_6;
            upR = _local_4;
            glyphR = _local_5;
            var _local_7:DisplayObject = _arg_1.downState;
            var _local_8:DisplayObject = glyphOf(_local_7);
            if (_local_8 == null)
            {
                return;
            };
            var _local_9:Rectangle = _local_7.getBounds(_local_7);
            _local_6 = noGlyph(_local_7, _local_8, _local_9);
            if (_local_6 == null)
            {
                return;
            };
            downArt = _local_6;
            downR = _local_9;
        }

        private static function glyphOf(_arg_1:DisplayObject):DisplayObject
        {
            var _local_5:DisplayObject;
            var _local_2:DisplayObjectContainer = (_arg_1 as DisplayObjectContainer);
            if (_local_2 == null)
            {
                return (null);
            };
            var _local_3:int = _local_2.numChildren;
            if ((((_local_3 >= 2) && (_local_2.getChildAt(0) is Shape)) && (_local_2.getChildAt((_local_3 - 1)) is Shape)))
            {
                return (_local_2.getChildAt((_local_3 - 1)));
            };
            var _local_4:int;
            while (_local_4 < _local_3)
            {
                _local_5 = glyphOf(_local_2.getChildAt(_local_4));
                if (_local_5 != null)
                {
                    return (_local_5);
                };
                _local_4++;
            };
            return (null);
        }

        private static function noGlyph(s:DisplayObject, x:DisplayObject, r:Rectangle):BitmapData
        {
            var k:Number = NativeArt.K;
            var bmd:BitmapData;
            x.visible = false;
            try
            {
                bmd = snap(s, new Matrix(k, 0, 0, k, (-(r.x) * k), (-(r.y) * k)), r.width, r.height);
            }
            catch(e:Error)
            {
                bmd = null;
            };
            x.visible = true;
            return (bmd);
        }

        private static function snap(_arg_1:DisplayObject, _arg_2:Matrix, _arg_3:Number, _arg_4:Number):BitmapData
        {
            if (((!(_arg_3 > 0)) || (!(_arg_4 > 0))))
            {
                return (null);
            };
            var _local_5:BitmapData = new BitmapData(Math.ceil((_arg_3 * NativeArt.K)), Math.ceil((_arg_4 * NativeArt.K)), true, 0);
            _local_5.drawWithQuality(_arg_1, _arg_2, null, null, null, true, StageQuality.HIGH);
            if (_local_5.getColorBoundsRect(0xFF000000, 0, false).isEmpty())
            {
                _local_5.dispose();
                return (null);
            };
            return (_local_5);
        }

        private static function fit(_arg_1:Graphics, _arg_2:BitmapData, _arg_3:Array, _arg_4:Number, _arg_5:Number):void
        {
            if (_arg_5 <= 0)
            {
                return;
            };
            var _local_6:Number = Math.min(_arg_3[1], (_arg_5 / 2));
            NativeArt.slice(_arg_1, _arg_2, _arg_4, _arg_5, _arg_3[0], _local_6, _arg_3[2], Math.min(_arg_3[3], (_arg_5 - _local_6)));
        }

        private static function ball(_arg_1:Graphics, _arg_2:Number, _arg_3:Number):void
        {
            var _local_4:Number = (Math.min(_arg_2, _arg_3) / 2);
            var _local_5:Matrix = new Matrix();
            _local_5.createGradientBox(_arg_2, _arg_3, (Math.PI / 2), 0, 0);
            _arg_1.lineStyle(1, INK, 1, true);
            _arg_1.beginGradientFill(GradientType.LINEAR, [16770186, 11565598], [1, 1], [0, 0xFF], _local_5);
            _arg_1.drawCircle((_arg_2 / 2), (_arg_3 / 2), (_local_4 - 0.5));
            _arg_1.endFill();
            _arg_1.lineStyle();
            _local_5.createGradientBox((_local_4 * 1.5), (_local_4 * 1.5), (Math.PI / 2), ((_arg_2 / 2) - (_local_4 * 0.75)), ((_arg_3 / 2) - (_local_4 * 0.75)));
            _arg_1.beginGradientFill(GradientType.LINEAR, [15216688, 0x7A0000], [1, 1], [0, 0xFF], _local_5);
            _arg_1.drawCircle((_arg_2 / 2), (_arg_3 / 2), (_local_4 * 0.72));
            _arg_1.endFill();
        }


        public function get boxW():int
        {
            return (this.pw);
        }

        public function get boxH():int
        {
            return ((this.mini) ? TOP : this.ph);
        }

        public function get fullH():int
        {
            return (this.ph);
        }

        public function setMinimized(_arg_1:Boolean, _arg_2:Boolean):void
        {
            this.mini = _arg_1;
            this.drawMin();
            removeEventListener(Event.ENTER_FRAME, this.onAnim);
            var _local_3:Number = ((_arg_1) ? TOP : this.ph);
            if (((!(_arg_2)) || (this.curH == _local_3)))
            {
                this.chromeTo(_local_3);
                return;
            };
            this.fromH = this.curH;
            this.animT0 = getTimer();
            addEventListener(Event.ENTER_FRAME, this.onAnim, false, 0, true);
        }

        public function set hold(_arg_1:Boolean):void
        {
            if (this.holdOn == _arg_1)
            {
                return;
            };
            this.holdOn = _arg_1;
            this.redraw(HOLD);
        }

        public function partOf(_arg_1:DisplayObject):String
        {
            var _local_3:int;
            var _local_2:DisplayObject = _arg_1;
            while (_local_2 != null)
            {
                if (_local_2 == this)
                {
                    return (FRAME);
                };
                if (_local_2 == this.closeObj)
                {
                    return (CLOSE);
                };
                if (_local_2 == this.minBtn)
                {
                    return (MIN);
                };
                if (_local_2 == this.titleBar)
                {
                    return (GRIP);
                };
                if (_local_2 == this.padS)
                {
                    return (PAD);
                };
                if (_local_2 == this.stripS)
                {
                    return (STRIP);
                };
                _local_3 = this.btns.indexOf(_local_2);
                if (_local_3 >= 0)
                {
                    return (this.parts[_local_3]);
                };
                _local_2 = _local_2.parent;
            };
            return (null);
        }

        public function press(_arg_1:String, _arg_2:Boolean):void
        {
            if (_arg_1 == PAD)
            {
                if (this.padOn == _arg_2)
                {
                    return;
                };
                this.padOn = _arg_2;
                this.drawPad();
                return;
            };
            if (_arg_1 == STRIP)
            {
                if (this.stripOn == _arg_2)
                {
                    return;
                };
                this.stripOn = _arg_2;
                this.drawStrip();
                return;
            };
            var _local_3:String = this.pressed;
            if (_arg_2)
            {
                this.pressed = _arg_1;
            }
            else
            {
                if (this.pressed == _arg_1)
                {
                    this.pressed = null;
                };
            };
            if (_local_3 == this.pressed)
            {
                return;
            };
            this.redraw(_local_3);
            this.redraw(this.pressed);
        }

        private function buildChrome():void
        {
            var bg:MovieClip;
            var cls:Class;
            bg = null;
            try
            {
                cls = (getDefinitionByName("LPFPanelBg") as Class);
            }
            catch(e:Error)
            {
                cls = null;
            };
            if (cls != null)
            {
                try
                {
                    bg = (new (cls)() as MovieClip);
                }
                catch(e2:Error)
                {
                    bg = null;
                };
            };
            if (bg == null)
            {
                this.buildFallbackChrome();
                return;
            };
            addChildAt(bg, 0);
            this.nbg = bg;
            try
            {
                bg.frame.width = this.pw;
                bg.frame.height = this.ph;
                bg.bg.width = (this.pw - 12);
                bg.bg.height = (this.ph - 10);
                bg.btnClose.x = (this.pw - 31);
                this.closeObj = (bg.btnClose as DisplayObject);
            }
            catch(e3:Error)
            {
            };
            try
            {
                if (("dragonLeft" in bg))
                {
                    bg.dragonLeft.visible = false;
                };
            }
            catch(e4:Error)
            {
            };
            try
            {
                if (("dragonRight" in bg))
                {
                    bg.dragonRight.visible = false;
                };
            }
            catch(e5:Error)
            {
            };
            try
            {
                bg.tTitle.text = TITLE;
                bg.tTitle.textColor = 0xFFFFFF;
                bg.tTitle.mouseEnabled = false;
                bg.tTitle.x = int(((this.pw / 2) - (bg.tTitle.width / 2)));
            }
            catch(e6:Error)
            {
            };
            grabArt(bg);
            this.pill = new Sprite();
            this.pillBg = new Shape();
            this.pillFr = new Shape();
            this.pill.addChild(this.pillBg);
            this.pill.addChild(this.pillFr);
            this.pill.visible = false;
            try
            {
                this.pillBg.x = bg.bg.x;
                this.pillBg.y = bg.bg.y;
                this.pillFr.x = bg.frame.x;
                this.pillFr.y = bg.frame.y;
                bg.addChildAt(this.pill, bg.getChildIndex(bg.bg));
            }
            catch(e7:Error)
            {
                bg.addChildAt(pill, 0);
            };
            if (this.closeObj != null)
            {
                this.closeR = this.closeObj.getBounds(this);
            };
            if ((this.closeObj is InteractiveObject))
            {
                TouchTargets.pad(InteractiveObject(this.closeObj), 44, 44);
            };
        }

        private function buildFallbackChrome():void
        {
            this.fbS = new Shape();
            plain(this.fbS.graphics, this.pw, this.ph);
            addChildAt(this.fbS, 0);
            var _local_1:TextField = MailArt.tf(14, 0xFFFFFF, true);
            _local_1.filters = [new DropShadowFilter(1, 45, 0, 0.6, 2, 2, 1, 1)];
            _local_1.text = TITLE;
            _local_1.x = int(((this.pw / 2) - (_local_1.width / 2)));
            _local_1.y = 10;
            addChild(_local_1);
            var _local_2:Sprite = new Sprite();
            var _local_3:Graphics = _local_2.graphics;
            _local_3.beginFill(3807770);
            _local_3.lineStyle(1, 9054762, 1, true);
            _local_3.drawRoundRect(0, 0, 22, 22, 6, 6);
            _local_3.endFill();
            var _local_4:TextField = MailArt.tf(12, 16748688, true);
            _local_4.text = "X";
            _local_4.x = Math.round(((22 - _local_4.width) / 2));
            _local_4.y = Math.round(((22 - _local_4.height) / 2));
            _local_2.addChild(_local_4);
            _local_2.x = (this.pw - 31);
            _local_2.y = 8;
            _local_2.mouseChildren = false;
            addChild(_local_2);
            this.closeR = new Rectangle(_local_2.x, _local_2.y, 22, 22);
            TouchTargets.pad(_local_2, 44, 44);
            this.closeObj = _local_2;
        }

        private function drawPill(_arg_1:Number):void
        {
            var _local_2:Graphics = this.pillFr.graphics;
            var _local_3:Graphics = this.pillBg.graphics;
            _local_2.clear();
            _local_3.clear();
            if (((frameArt == null) || (bgArt == null)))
            {
                plain(_local_2, this.pw, _arg_1);
                return;
            };
            fit(_local_3, bgArt, bgIn, (this.pw - 12), (_arg_1 - 10));
            fit(_local_2, frameArt, frameIn, this.pw, _arg_1);
        }

        private function chromeTo(_arg_1:Number):void
        {
            var _local_3:Number;
            _arg_1 = Math.round(_arg_1);
            this.curH = _arg_1;
            var _local_2:* = (_arg_1 >= this.ph);
            if (this.fbS != null)
            {
                this.fbS.graphics.clear();
                plain(this.fbS.graphics, this.pw, _arg_1);
            };
            if (this.pill != null)
            {
                try
                {
                    this.nbg.frame.visible = _local_2;
                    this.nbg.bg.visible = _local_2;
                }
                catch(e:Error)
                {
                };
                this.pill.visible = (!(_local_2));
                if (!_local_2)
                {
                    this.drawPill(_arg_1);
                };
            };
            _local_3 = ((_arg_1 - TOP) / (this.ph - TOP));
            this.bodyS.visible = (_local_3 > 0);
            this.bodyS.alpha = ((_local_3 < 1) ? _local_3 : 1);
            this.bodyS.scrollRect = ((_local_2) ? null : new Rectangle(0, 0, this.pw, Math.max(1, (_arg_1 - (BOT / 2)))));
        }

        private function onAnim(_arg_1:Event):void
        {
            var _local_2:Number = ((this.mini) ? TOP : this.ph);
            var _local_3:Number = ((getTimer() - this.animT0) / ANIM_MS);
            if (_local_3 >= 1)
            {
                removeEventListener(Event.ENTER_FRAME, this.onAnim);
                this.chromeTo(_local_2);
                return;
            };
            _local_3 = (1 - ((1 - _local_3) * (1 - _local_3)));
            this.chromeTo((this.fromH + ((_local_2 - this.fromH) * _local_3)));
        }

        private function buildMin():void
        {
            var _local_7:Number;
            var _local_1:Rectangle = ((this.closeR != null) ? this.closeR : new Rectangle((this.pw - 31), 8, 22, 22));
            this.minBtn = new Sprite();
            this.minBtn.mouseChildren = false;
            this.minBtn.x = Math.round(((_local_1.x - MIN_GAP) - _local_1.width));
            this.minBtn.y = _local_1.y;
            var _local_2:Number = ((_local_1.x - this.minBtn.x) - _local_1.width);
            var _local_3:Number = ((Mobile.active) ? Math.max(0, ((44 - _local_1.width) / 2)) : 0);
            var _local_4:Number = ((Mobile.active) ? Math.max(0, ((44 - _local_1.height) / 2)) : 0);
            var _local_5:Graphics = this.minBtn.graphics;
            _local_5.beginFill(0, 0);
            _local_5.drawRect(-(_local_3), -(_local_4), ((_local_1.width + _local_3) + Math.min(_local_3, (_local_2 / 2))), (_local_1.height + (_local_4 * 2)));
            _local_5.endFill();
            var _local_6:Sprite = new Sprite();
            this.minFace = new Shape();
            this.minGlyph = new Shape();
            _local_6.addChild(this.minFace);
            _local_6.addChild(this.minGlyph);
            if (upArt != null)
            {
                this.minR = upR;
                this.minG = glyphR;
                _local_7 = (_local_1.width / upR.width);
                _local_6.scaleX = (_local_6.scaleY = _local_7);
                _local_6.x = (-(upR.x) * _local_7);
                _local_6.y = (-(upR.y) * _local_7);
            }
            else
            {
                this.minR = new Rectangle(0, 0, _local_1.width, _local_1.height);
                this.minG = new Rectangle((_local_1.width * 0.27), (_local_1.height * 0.3), (_local_1.width * 0.46), (_local_1.height * 0.4));
            };
            this.minBtn.addChild(_local_6);
            addChild(this.minBtn);
            this.drawMin();
        }

        private function drawMin():void
        {
            if (this.minBtn == null)
            {
                return;
            };
            var _local_1:* = (this.pressed == MIN);
            var _local_2:Boolean = ((_local_1) && (!(downArt == null)));
            var _local_3:BitmapData = ((_local_2) ? downArt : upArt);
            var _local_4:Rectangle = ((_local_2) ? downR : upR);
            var _local_5:Graphics = this.minFace.graphics;
            _local_5.clear();
            if (_local_3 != null)
            {
                _local_5.beginBitmapFill(_local_3, new Matrix((1 / NativeArt.K), 0, 0, (1 / NativeArt.K), _local_4.x, _local_4.y), false, true);
                _local_5.drawRect(_local_4.x, _local_4.y, _local_4.width, _local_4.height);
                _local_5.endFill();
            }
            else
            {
                ball(_local_5, this.minR.width, this.minR.height);
            };
            var _local_6:Number = (((_local_1) && (!(_local_2))) ? 0.82 : 1);
            this.minFace.transform.colorTransform = new ColorTransform(_local_6, _local_6, _local_6);
            var _local_7:Graphics = this.minGlyph.graphics;
            _local_7.clear();
            var _local_8:Number = (this.minG.x + (this.minG.width / 2));
            var _local_9:Number = (this.minG.y + (this.minG.height / 2));
            var _local_10:Number = (this.minG.width * 0.45);
            var _local_11:Number = (_local_10 * 0.6);
            var _local_12:uint = ((_local_1) ? LIT_EDGE : CHEVRON);
            if (this.mini)
            {
                this.chevron(_local_7, _local_8, (_local_9 - (_local_11 / 2)), _local_10, _local_11, 1, _local_12);
            }
            else
            {
                this.chevron(_local_7, _local_8, (_local_9 + (_local_11 / 2)), _local_10, _local_11, -1, _local_12);
            };
        }

        private function surface(_arg_1:int, _arg_2:int):Sprite
        {
            var _local_3:Sprite = new Sprite();
            _local_3.mouseChildren = false;
            _local_3.x = _arg_1;
            _local_3.y = _arg_2;
            this.bodyS.addChild(_local_3);
            return (_local_3);
        }

        private function well(_arg_1:Sprite, _arg_2:int, _arg_3:int, _arg_4:Boolean):Graphics
        {
            var _local_5:Graphics = _arg_1.graphics;
            _local_5.clear();
            _local_5.lineStyle(1, 0x2A2A2A, 1, true);
            _local_5.beginFill(657930);
            _local_5.drawRoundRect(0, 0, _arg_2, _arg_3, WELL_R, WELL_R);
            _local_5.endFill();
            _local_5.lineStyle(1, ((_arg_4) ? LIT_EDGE : EDGE), ((_arg_4) ? 0.85 : 0.3), true);
            _local_5.drawRoundRect(2.5, 2.5, (_arg_2 - 5), (_arg_3 - 5), (WELL_R - 4), (WELL_R - 4));
            _local_5.lineStyle();
            _arg_1.filters = ((_arg_4) ? [INSET, LIT] : [INSET]);
            return (_local_5);
        }

        private function drawPad():void
        {
            var _local_1:Graphics = this.well(this.padS, this.padW, this.padH, this.padOn);
            var _local_2:Number = ((Math.min(this.padW, this.padH) * 0.22) / 18.6);
            var _local_3:Number = Math.round(((this.padW / 2) - (5.9 * _local_2)));
            var _local_4:Number = Math.round(((this.padH / 2) - (9.3 * _local_2)));
            _local_1.lineStyle(1.5, ((this.padOn) ? LIT_EDGE : EDGE), ((this.padOn) ? 0.6 : 0.3), true, LineScaleMode.NORMAL, CapsStyle.NONE, JointStyle.MITER, 3);
            _local_1.beginFill(EDGE, ((this.padOn) ? 0.14 : 0.06));
            _local_1.moveTo((_local_3 + (ARROW[0] * _local_2)), (_local_4 + (ARROW[1] * _local_2)));
            var _local_5:int = 2;
            while (_local_5 < ARROW.length)
            {
                _local_1.lineTo((_local_3 + (ARROW[_local_5] * _local_2)), (_local_4 + (ARROW[(_local_5 + 1)] * _local_2)));
                _local_5 = (_local_5 + 2);
            };
            _local_1.lineTo((_local_3 + (ARROW[0] * _local_2)), (_local_4 + (ARROW[1] * _local_2)));
            _local_1.endFill();
            _local_1.lineStyle();
        }

        private function drawStrip():void
        {
            var _local_1:Graphics = this.well(this.stripS, this.stripW, this.stripH, this.stripOn);
            var _local_2:Number = (Math.round((this.stripW / 2)) + 0.5);
            var _local_3:Number = Math.max(6, Math.round((this.stripW * 0.24)));
            var _local_4:Number = Math.max(4, Math.round((_local_3 * 0.6)));
            var _local_5:Number = 10;
            var _local_6:Number = (this.stripH - 10);
            var _local_7:uint = ((this.stripOn) ? LIT_EDGE : CHEVRON);
            this.chevron(_local_1, _local_2, _local_5, _local_3, _local_4, 1, _local_7);
            this.chevron(_local_1, _local_2, _local_6, _local_3, _local_4, -1, _local_7);
            var _local_8:Number = Math.max(5, Math.round((this.stripW * 0.28)));
            var _local_9:int = ((_local_5 + _local_4) + 10);
            var _local_10:int = ((_local_6 - _local_4) - 10);
            var _local_11:int = _local_9;
            while (_local_11 <= _local_10)
            {
                _local_1.lineStyle(1, 0, 0.9, true);
                _local_1.moveTo((_local_2 - _local_8), (_local_11 + 0.5));
                _local_1.lineTo((_local_2 + _local_8), (_local_11 + 0.5));
                _local_1.lineStyle(1, ((this.stripOn) ? LIT_EDGE : EDGE), ((this.stripOn) ? 0.45 : 0.22), true);
                _local_1.moveTo((_local_2 - _local_8), (_local_11 + 1.5));
                _local_1.lineTo((_local_2 + _local_8), (_local_11 + 1.5));
                _local_11 = (_local_11 + 6);
            };
            _local_1.lineStyle();
        }

        private function chevron(_arg_1:Graphics, _arg_2:Number, _arg_3:Number, _arg_4:Number, _arg_5:Number, _arg_6:int, _arg_7:uint):void
        {
            var _local_8:Number = Math.max(2, Math.round((_arg_4 * 0.35)));
            _arg_1.lineStyle((_local_8 + 2), INK, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND, JointStyle.MITER, 3);
            _arg_1.moveTo((_arg_2 - _arg_4), (_arg_3 + (_arg_5 * _arg_6)));
            _arg_1.lineTo(_arg_2, _arg_3);
            _arg_1.lineTo((_arg_2 + _arg_4), (_arg_3 + (_arg_5 * _arg_6)));
            _arg_1.lineStyle(_local_8, _arg_7, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND, JointStyle.MITER, 3);
            _arg_1.moveTo((_arg_2 - _arg_4), (_arg_3 + (_arg_5 * _arg_6)));
            _arg_1.lineTo(_arg_2, _arg_3);
            _arg_1.lineTo((_arg_2 + _arg_4), (_arg_3 + (_arg_5 * _arg_6)));
        }

        private function makeBtn(_arg_1:String, _arg_2:String, _arg_3:int, _arg_4:int, _arg_5:int, _arg_6:int):void
        {
            var _local_7:Sprite = new Sprite();
            _local_7.mouseChildren = false;
            _local_7.x = _arg_3;
            _local_7.y = _arg_4;
            var _local_8:Shape = new Shape();
            VolumeButton.paintFace(_local_8.graphics, _arg_5, _arg_6);
            _local_7.addChild(_local_8);
            var _local_9:Sprite = new Sprite();
            var _local_10:TextField = MailArt.tf(Math.max(13, Math.round((_arg_6 * 0.3))), 0xFFFFFF, true);
            _local_10.filters = [OUTLINE];
            _local_10.text = _arg_2;
            var _local_11:Number = ((_arg_6 / BASE) * 0.8);
            var _local_12:Number = (14 * _local_11);
            var _local_13:Number = Math.round((5 * _local_11));
            var _local_14:Shape = new Shape();
            _local_14.scaleX = (_local_14.scaleY = _local_11);
            _local_14.filters = [GLYPH_OUTLINE];
            var _local_15:Number = (((_local_12 + _local_13) + _local_10.width) - 4);
            if (_local_15 > (_arg_5 - 12))
            {
                _local_14.visible = false;
                _local_15 = (_local_10.width - 4);
            };
            var _local_16:Number = Math.round(((_arg_5 - _local_15) / 2));
            if (_local_14.visible)
            {
                _local_14.x = Math.round((_local_16 + (_local_12 / 2)));
                _local_14.y = Math.round((_arg_6 / 2));
                _local_10.x = (Math.round(((_local_16 + _local_12) + _local_13)) - 2);
            }
            else
            {
                _local_10.x = (_local_16 - 2);
            };
            _local_10.y = Math.round(((_arg_6 - _local_10.height) / 2));
            _local_9.addChild(_local_14);
            _local_9.addChild(_local_10);
            _local_7.addChild(_local_9);
            this.bodyS.addChild(_local_7);
            this.parts.push(_arg_1);
            this.btns.push(_local_7);
            this.faces.push(_local_8);
            this.bodies.push(_local_9);
            this.glyphs.push(_local_14);
            this.drawBtn((this.btns.length - 1));
        }

        private function redraw(_arg_1:String):void
        {
            if (_arg_1 == null)
            {
                return;
            };
            if (_arg_1 == MIN)
            {
                this.drawMin();
                return;
            };
            var _local_2:int = this.parts.indexOf(_arg_1);
            if (_local_2 >= 0)
            {
                this.drawBtn(_local_2);
            };
        }

        private function drawBtn(_arg_1:int):void
        {
            var _local_2:String = this.parts[_arg_1];
            var _local_3:* = (_local_2 == this.pressed);
            var _local_4:Boolean = ((_local_2 == HOLD) && (this.holdOn));
            var _local_5:Shape = this.faces[_arg_1];
            var _local_6:Number = (((_local_4) ? 0.72 : 1) * ((_local_3) ? 0.82 : 1));
            _local_5.transform.colorTransform = new ColorTransform(_local_6, _local_6, _local_6);
            _local_5.y = ((_local_3) ? 1 : 0);
            _local_5.filters = ((_local_4) ? [SEL_GLOW, SHADOW] : [SHADOW]);
            Sprite(this.bodies[_arg_1]).y = ((_local_3) ? 1 : 0);
            this.drawGlyph(Shape(this.glyphs[_arg_1]).graphics, _local_2);
        }

        private function drawGlyph(_arg_1:Graphics, _arg_2:String):void
        {
            var _local_4:int;
            var _local_3:uint = 0xFFFFFF;
            _arg_1.clear();
            if (((_arg_2 == LEFT) || (_arg_2 == RIGHT)))
            {
                _local_4 = ((_arg_2 == LEFT) ? -1 : 1);
                _arg_1.beginFill(_local_3);
                _arg_1.moveTo(0, -10);
                _arg_1.lineTo(_local_4, -10);
                _arg_1.curveTo((_local_4 * 7), -10, (_local_4 * 7), -4);
                _arg_1.lineTo((_local_4 * 7), -2);
                _arg_1.lineTo(0, -2);
                _arg_1.lineTo(0, -10);
                _arg_1.endFill();
                _arg_1.lineStyle(2, _local_3, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND, JointStyle.ROUND);
                _arg_1.drawRoundRect(-7, -10, 14, 20, 12, 12);
                _arg_1.moveTo(-7, -2);
                _arg_1.lineTo(7, -2);
                _arg_1.moveTo(0, -10);
                _arg_1.lineTo(0, -2);
                return;
            };
            _arg_1.beginFill(_local_3);
            _arg_1.drawRoundRect(-7, -1, 14, 11, 4, 4);
            _arg_1.endFill();
            _arg_1.beginFill(0);
            _arg_1.drawCircle(0, 3.5, 1.8);
            _arg_1.drawRect(-0.8, 3.5, 1.6, 3.5);
            _arg_1.endFill();
            _arg_1.lineStyle(2.5, _local_3, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND, JointStyle.ROUND);
            if (this.holdOn)
            {
                _arg_1.moveTo(-4.5, -1);
                _arg_1.lineTo(-4.5, -5);
                _arg_1.curveTo(-4.5, -9.5, 0, -9.5);
                _arg_1.curveTo(4.5, -9.5, 4.5, -5);
                _arg_1.lineTo(4.5, -1);
            }
            else
            {
                _arg_1.moveTo(-4.5, -1);
                _arg_1.lineTo(-4.5, -6);
                _arg_1.curveTo(-4.5, -10.5, 0, -10.5);
                _arg_1.curveTo(4.5, -10.5, 4.5, -6);
                _arg_1.lineTo(4.5, -4.5);
            };
        }


    }
}//package liteAssets.mobile

