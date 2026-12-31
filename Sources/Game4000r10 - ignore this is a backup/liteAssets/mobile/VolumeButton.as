// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.VolumeButton

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.filters.DropShadowFilter;
    import flash.filters.GlowFilter;
    import flash.display.BitmapData;
    import flash.filters.ColorMatrixFilter;
    import flash.display.Shape;
    import flash.text.TextField;
    import flash.display.Stage;
    import flash.display.DisplayObject;
    import flash.geom.Rectangle;
    import flash.display.SimpleButton;
    import flash.display.MovieClip;
    import flash.display.Graphics;
    import flash.geom.Matrix;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.draw.*;
    import flash.utils.*;
    import flash.filters.*;

    public class VolumeButton extends Sprite 
    {

        private static const K:Number = 2;
        private static const SL:int = 7;
        private static const ST:int = 7;
        private static const SR:int = 7;
        private static const SB:int = 7;
        private static const SHADOW:DropShadowFilter = new DropShadowFilter(2, 90, 0, 0.5, 4, 4, 1, 2);
        private static const SEL_GLOW:GlowFilter = new GlowFilter(16767083, 0.9, 10, 10, 2, 2);
        private static const OUTLINE:GlowFilter = new GlowFilter(0, 1, 3, 3, 10, 1);
        private static const GLYPH_OUTLINE:GlowFilter = new GlowFilter(0, 1, 3, 3, 8, 2);
        private static var art:BitmapData;
        private static var tried:Boolean = false;
        private static const GRAY:ColorMatrixFilter = new ColorMatrixFilter([0.3, 0.59, 0.11, 0, 0, 0.3, 0.59, 0.11, 0, 0, 0.3, 0.59, 0.11, 0, 0, 0, 0, 0, 1, 0]);

        private var bw:int;
        private var bh:int;
        private var hover:Boolean = false;
        private var sel:Boolean = false;
        private var down:Boolean = false;
        private var dimmed:Boolean = false;
        private var face:Shape;
        private var tf:TextField;
        private var glyph:Shape;
        private var st:Stage;

        public function VolumeButton(_arg_1:int, _arg_2:int, _arg_3:String=null, _arg_4:int=13)
        {
            this.bw = _arg_1;
            this.bh = _arg_2;
            buttonMode = true;
            useHandCursor = true;
            mouseChildren = false;
            this.face = new Shape();
            paintFace(this.face.graphics, _arg_1, _arg_2);
            addChild(this.face);
            if (_arg_3 != null)
            {
                this.tf = MailArt.tf(_arg_4, 0xFFFFFF, true);
                this.tf.filters = [OUTLINE];
                this.tf.text = _arg_3;
                addChild(this.tf);
            }
            else
            {
                this.glyph = new Shape();
                this.glyph.filters = [GLYPH_OUTLINE];
                this.glyph.scaleX = (this.glyph.scaleY = Math.max(1, (Math.min(_arg_1, _arg_2) / 40)));
                addChild(this.glyph);
            };
            addEventListener(MouseEvent.ROLL_OVER, this.onOver, false, 0, true);
            addEventListener(MouseEvent.ROLL_OUT, this.onOut, false, 0, true);
            addEventListener(MouseEvent.MOUSE_DOWN, this.onDown, false, 0, true);
            this.redraw();
        }

        public static function captureNative(_arg_1:SimpleButton):void
        {
            var _local_2:DisplayObject;
            var _local_3:Rectangle;
            var _local_4:BitmapData;
            if (((!(art == null)) || (_arg_1 == null)))
            {
                return;
            };
            try
            {
                _local_2 = _arg_1.upState;
                if (_local_2 == null)
                {
                    return;
                };
                _local_3 = _local_2.getBounds(_local_2);
                if (((_local_3.width < ((SL + SR) + 4)) || (_local_3.height < ((ST + SB) + 4))))
                {
                    return;
                };
                _local_4 = new BitmapData(Math.ceil((_local_3.width * K)), Math.ceil((_local_3.height * K)), true, 0);
                _local_4.drawWithQuality(_local_2, new Matrix(K, 0, 0, K, (-(_local_3.x) * K), (-(_local_3.y) * K)), null, null, null, true, StageQuality.HIGH);
                if (_local_4.getColorBoundsRect(0xFF000000, 0, false).isEmpty())
                {
                    _local_4.dispose();
                }
                else
                {
                    art = _local_4;
                };
            }
            catch(e:Error)
            {
            };
        }

        public static function ensureArt():void
        {
            var _local_1:Class;
            var _local_2:MovieClip;
            if (((!(art == null)) || (tried)))
            {
                return;
            };
            tried = true;
            try
            {
                _local_1 = (getDefinitionByName("mcOption") as Class);
                _local_2 = ((_local_1 != null) ? (new _local_1(Mobile.game) as MovieClip) : null);
                if (_local_2 == null)
                {
                    return;
                };
                var _local_3:* = _local_2;
                (_local_3["addFrameScript"](0, null));
                _local_2.stop();
                captureNative((_local_2.getChildByName("btnMusic") as SimpleButton));
            }
            catch(e:Error)
            {
            };
        }

        public static function paintFace(_arg_1:Graphics, _arg_2:int, _arg_3:int):void
        {
            ensureArt();
            if (art != null)
            {
                slice(_arg_1, art, _arg_2, _arg_3);
            }
            else
            {
                paintRed(_arg_1, _arg_2, _arg_3);
            };
        }

        private static function slice(_arg_1:Graphics, _arg_2:BitmapData, _arg_3:int, _arg_4:int):void
        {
            var _local_11:int;
            var _local_12:Number;
            var _local_13:Number;
            var _local_14:Number;
            var _local_15:Number;
            var _local_5:Array = [0, (SL * K), (_arg_2.width - (SR * K)), _arg_2.width];
            var _local_6:Array = [0, (ST * K), (_arg_2.height - (SB * K)), _arg_2.height];
            var _local_7:Array = [0, SL, (_arg_3 - SR), _arg_3];
            var _local_8:Array = [0, ST, (_arg_4 - SB), _arg_4];
            var _local_9:Matrix = new Matrix();
            var _local_10:int;
            while (_local_10 < 3)
            {
                _local_11 = 0;
                while (_local_11 < 3)
                {
                    _local_12 = (_local_7[(_local_11 + 1)] - _local_7[_local_11]);
                    _local_13 = (_local_8[(_local_10 + 1)] - _local_8[_local_10]);
                    if (!((_local_12 <= 0) || (_local_13 <= 0)))
                    {
                        _local_14 = (_local_12 / (_local_5[(_local_11 + 1)] - _local_5[_local_11]));
                        _local_15 = (_local_13 / (_local_6[(_local_10 + 1)] - _local_6[_local_10]));
                        _local_9.setTo(_local_14, 0, 0, _local_15, (_local_7[_local_11] - (_local_5[_local_11] * _local_14)), (_local_8[_local_10] - (_local_6[_local_10] * _local_15)));
                        _arg_1.beginBitmapFill(_arg_2, _local_9, false, true);
                        _arg_1.drawRect(_local_7[_local_11], _local_8[_local_10], _local_12, _local_13);
                        _arg_1.endFill();
                    };
                    _local_11++;
                };
                _local_10++;
            };
        }

        private static function paintRed(_arg_1:Graphics, _arg_2:int, _arg_3:int):void
        {
            var _local_4:Matrix = new Matrix();
            _arg_1.beginFill(0);
            _arg_1.drawRoundRect(0, 0, _arg_2, _arg_3, 8, 8);
            _arg_1.endFill();
            _local_4.createGradientBox(_arg_2, _arg_3, (Math.PI / 2), 0, 0);
            _arg_1.beginGradientFill(GradientType.LINEAR, [16048765, 13408563, 8610593], [1, 1, 1], [0, 110, 0xFF], _local_4);
            _arg_1.drawRoundRect(1, 1, (_arg_2 - 2), (_arg_3 - 2), 6, 6);
            _arg_1.endFill();
            _arg_1.beginFill(0);
            _arg_1.drawRect(3, 3, (_arg_2 - 6), (_arg_3 - 6));
            _arg_1.endFill();
            _local_4.createGradientBox((_arg_2 - 8), (_arg_3 - 8), (Math.PI / 2), 4, 4);
            _arg_1.beginGradientFill(GradientType.LINEAR, [0x8E0000, 0x9E0000, 0xC80000, 15747144], [1, 1, 1, 1], [0, 118, 126, 0xFF], _local_4);
            _arg_1.drawRect(4, 4, (_arg_2 - 8), (_arg_3 - 8));
            _arg_1.endFill();
            var _local_5:Number = Math.max(2, Math.round(((_arg_3 - 8) * 0.14)));
            _arg_1.beginFill(16764057, 0.9);
            _arg_1.drawRoundRect(7, 5, (_arg_2 - 14), _local_5, _local_5, _local_5);
            _arg_1.endFill();
            _arg_1.beginFill(16764057, 0.7);
            _arg_1.drawRect(5, ((_arg_3 - 5) - (_local_5 * 0.6)), (_arg_2 - 10), (_local_5 * 0.6));
            _arg_1.endFill();
        }


        public function get selected():Boolean
        {
            return (this.sel);
        }

        public function set selected(_arg_1:Boolean):void
        {
            if (_arg_1 == this.sel)
            {
                return;
            };
            this.sel = _arg_1;
            this.redraw();
        }

        public function get dim():Boolean
        {
            return (this.dimmed);
        }

        public function set dim(_arg_1:Boolean):void
        {
            if (_arg_1 == this.dimmed)
            {
                return;
            };
            this.dimmed = _arg_1;
            this.redraw();
        }

        public function set label(_arg_1:String):void
        {
            if (((this.tf == null) || (this.tf.text == _arg_1)))
            {
                return;
            };
            this.tf.text = _arg_1;
            this.redraw();
        }

        public function speaker(_arg_1:Number, _arg_2:Boolean):void
        {
            var _local_6:Number;
            var _local_7:Number;
            if (this.glyph == null)
            {
                return;
            };
            if (this.sel != _arg_2)
            {
                this.sel = _arg_2;
                this.redraw();
            };
            var _local_3:Graphics = this.glyph.graphics;
            _local_3.clear();
            _local_3.lineStyle();
            _local_3.beginFill(0xFFFFFF);
            _local_3.moveTo(-10, -4);
            _local_3.lineTo(-6, -4);
            _local_3.lineTo(-1, -9);
            _local_3.lineTo(-1, 9);
            _local_3.lineTo(-6, 4);
            _local_3.lineTo(-10, 4);
            _local_3.lineTo(-10, -4);
            _local_3.endFill();
            if (_arg_2)
            {
                _local_3.lineStyle(2.5, 0xFFFFFF, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND);
                _local_3.moveTo(3, -4);
                _local_3.lineTo(11, 4);
                _local_3.moveTo(3, 4);
                _local_3.lineTo(11, -4);
                return;
            };
            var _local_4:int = ((_arg_1 <= 0) ? 0 : ((_arg_1 < 34) ? 1 : ((_arg_1 < 67) ? 2 : 3)));
            _local_3.lineStyle(2, 0xFFFFFF, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND);
            var _local_5:int;
            while (_local_5 < _local_4)
            {
                _local_6 = (5 + (_local_5 * 4));
                _local_7 = (_local_6 * 0.7071);
                _local_3.moveTo((-1 + _local_7), -(_local_7));
                _local_3.curveTo((-1 + (_local_6 * 1.2929)), 0, (-1 + _local_7), _local_7);
                _local_5++;
            };
        }

        private function onOver(_arg_1:MouseEvent):void
        {
            if (this.hover)
            {
                return;
            };
            this.hover = true;
            this.redraw();
        }

        private function onOut(_arg_1:MouseEvent):void
        {
            if (!this.hover)
            {
                return;
            };
            this.hover = false;
            this.redraw();
        }

        private function onDown(_arg_1:MouseEvent):void
        {
            if (stage == null)
            {
                return;
            };
            this.endPress();
            this.down = true;
            this.st = stage;
            this.st.addEventListener(MouseEvent.MOUSE_UP, this.onUp, false, 0, true);
            this.redraw();
        }

        private function onUp(_arg_1:MouseEvent):void
        {
            this.endPress();
            this.redraw();
        }

        private function endPress():void
        {
            if (this.st != null)
            {
                this.st.removeEventListener(MouseEvent.MOUSE_UP, this.onUp);
                this.st = null;
            };
            this.down = false;
        }

        private function redraw():void
        {
            var _local_1:int = ((this.down) ? 1 : 0);
            var _local_2:Number = ((((this.sel) ? 0.72 : 1) * ((this.down) ? 0.82 : 1)) * ((this.dimmed) ? 0.5 : 1));
            var _local_3:Number = (((((this.hover) && (!(this.down))) && (!(this.sel))) && (!(Mobile.active))) ? 20 : 0);
            this.face.transform.colorTransform = new ColorTransform(_local_2, _local_2, _local_2, 1, _local_3, _local_3, _local_3, 0);
            this.face.y = _local_1;
            this.face.filters = (((this.sel) && (!(this.tf == null))) ? [SEL_GLOW, SHADOW] : ((this.dimmed) ? [GRAY, SHADOW] : [SHADOW]));
            if (this.tf != null)
            {
                this.tf.textColor = ((this.dimmed) ? 0xB0B0B0 : 0xFFFFFF);
                this.tf.x = Math.round(((this.bw - this.tf.width) / 2));
                this.tf.y = (Math.round(((this.bh - this.tf.height) / 2)) + _local_1);
            };
            if (this.glyph != null)
            {
                this.glyph.x = Math.round(((this.bw / 2) - (2 * this.glyph.scaleX)));
                this.glyph.y = (Math.round((this.bh / 2)) + _local_1);
            };
        }


    }
}//package liteAssets.mobile

