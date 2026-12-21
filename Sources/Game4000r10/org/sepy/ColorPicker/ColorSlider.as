// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//org.sepy.ColorPicker.ColorSlider

package org.sepy.ColorPicker
{
    import flash.display.MovieClip;
    import flash.display.BitmapData;
    import flash.events.MouseEvent;
    import flash.geom.Matrix;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;

    public class ColorSlider extends MovieClip 
    {

        private var mc:MovieClip;
        private var slider:MovieClip;
        private var _color:Number;
        private var bmp:BitmapData;
        private var down:Boolean = false;

        public function ColorSlider()
        {
            addFrameScript(0, this.frame1);
            this.mc = new MovieClip();
            this.mc.name = "mc";
            this.addChildAt(this.mc, 1);
            this.mc.x = 1;
            this.mc.y = 1;
            this.mc.useHandCursor = false;
            this.addEventListener(MouseEvent.MOUSE_DOWN, this.onPressDown, false, 0, true);
            this.slider = new slider_mc();
            this.slider.name = "slider";
            this.addChildAt(this.slider, 2);
            this.slider.x = 15;
            this.slider.y = 98;
        }

        private function onPressDown(_arg_1:MouseEvent):void
        {
            stage.addEventListener(MouseEvent.MOUSE_UP, this.onUp, false, 0, true);
            stage.addEventListener(MouseEvent.MOUSE_MOVE, this.onMove, false, 0, true);
            this.changing(mouseY);
        }

        private function onUp(_arg_1:MouseEvent):void
        {
            stage.removeEventListener(MouseEvent.MOUSE_UP, this.onUp, false);
            stage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onMove, false);
        }

        private function onMove(_arg_1:MouseEvent):void
        {
            if (((mouseY >= 0) && (mouseY <= this.mc.height)))
            {
                this.changing(mouseY);
            };
        }

        private function changing(_arg_1:Number):*
        {
            this.slider.y = _arg_1;
            var _local_2:Number = this.bmp.getPixel(5, this.slider.y);
            MovieClip(parent).changing(_local_2);
        }

        public function getCurrentColor():Number
        {
            return (this.bmp.getPixel(5, this.slider.y));
        }

        public function set color(_arg_1:Number):void
        {
            this._color = _arg_1;
            this.draw();
        }

        public function get color():Number
        {
            return (this._color);
        }

        private function draw():void
        {
            this.mc.graphics.clear();
            var _local_1:Array = [0, this.color, 0xFFFFFF];
            var _local_2:Array = [100, 100, 100];
            var _local_3:Array = [0, 127, 0xFF];
            var _local_4:Matrix = new Matrix();
            _local_4.createGradientBox(187, 187, ((270 * Math.PI) / 180));
            this.mc.graphics.clear();
            this.mc.graphics.beginGradientFill("linear", _local_1, _local_2, _local_3, (_local_4 as Matrix), "reflect", "linear");
            this.mc.graphics.moveTo(0, 0);
            this.mc.graphics.lineTo(12, 0);
            this.mc.graphics.lineTo(12, 187);
            this.mc.graphics.lineTo(0, 187);
            this.mc.graphics.lineTo(0, 0);
            this.mc.graphics.endFill();
            if (this.bmp != null)
            {
                this.bmp.dispose();
            };
            this.bmp = new BitmapData(this.mc.width, this.mc.height, false);
            this.bmp.draw(this.mc);
        }

        internal function frame1():*
        {
            stop();
        }


    }
}//package org.sepy.ColorPicker

