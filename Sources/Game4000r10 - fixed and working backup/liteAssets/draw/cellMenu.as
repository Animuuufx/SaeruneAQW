// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.cellMenu

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.filters.ColorMatrixFilter;
    import liteAssets.mobile.TouchScroll;
    import fl.motion.AdjustColor;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.system.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import flash.net.*;
    import flash.ui.*;
    import flash.utils.*;
    import fl.motion.*;
    import flash.filters.*;

    public class cellMenu extends MovieClip 
    {

        public var inner_menu:MovieClip;
        internal var rootClass:MovieClip;
        private var inactive:ColorMatrixFilter;
        private var touch:TouchScroll;
        private var isOpen:Boolean = false;
        private var possiblePads:Array = ["Spawn", "Center", "Left", "Right", "Top", "Bottom", "Up", "Down"];

        public function cellMenu(_arg_1:MovieClip)
        {
            this.rootClass = _arg_1;
            var _local_2:AdjustColor = new AdjustColor();
            _local_2.saturation = -100;
            _local_2.brightness = -100;
            _local_2.contrast = 0;
            _local_2.hue = 0;
            this.inactive = new ColorMatrixFilter(_local_2.CalculateFinalFlatArray());
            this.name = "cellMenu";
            this.visible = true;
            this.onSetup();
        }

        public function onSetup():void
        {
            this.rootClass.ui.mcInterface.addChild(this);
            this.rootClass.ui.mcInterface.setChildIndex(this.rootClass.ui.mcInterface.getChildByName("cellMenu"), 0);
            this.x = 808;
            this.y = -530;
            this.inner_menu.visible = true;
            this.inner_menu.height = 42.8;
            this.inner_menu.addEventListener(MouseEvent.ROLL_OVER, this.onRollOverAttached, false, 0, true);
            this.inner_menu.addEventListener(MouseEvent.ROLL_OUT, this.onRollOutAttached, false, 0, true);
            this.inner_menu.addEventListener(MouseEvent.CLICK, this.onToggleAttached, false, 0, true);
            this.inner_menu.filters = [this.inactive];
            this.touch = TouchScroll.attach(this, this.touchGet, this.touchSet, this.touchMax);
        }

        private function touchGet():Number
        {
            return (Math.max(0, (-521 - this.y)));
        }

        private function touchSet(_arg_1:Number):void
        {
            this.y = (-521 - _arg_1);
        }

        private function touchMax():Number
        {
            return (Math.max(0, (this.height - 50)));
        }

        public function cleanup():void
        {
            if (this.touch != null)
            {
                this.touch.detach();
                this.touch = null;
            };
            this.inner_menu.removeEventListener(MouseEvent.ROLL_OVER, this.onRollOverAttached);
            this.inner_menu.removeEventListener(MouseEvent.ROLL_OUT, this.onRollOutAttached);
            this.inner_menu.removeEventListener(MouseEvent.CLICK, this.onToggleAttached);
            parent.removeChild(this);
        }

        public function isMenuOpen():Boolean
        {
            return (this.isOpen);
        }

        public function onRollOverAttached(_arg_1:MouseEvent):void
        {
            if (this.isOpen)
            {
                return;
            };
            this.y = -521;
        }

        public function onRollOutAttached(_arg_1:MouseEvent):void
        {
            if (this.isOpen)
            {
                return;
            };
            this.y = -530;
        }

        public function toggle():void
        {
            this.inner_menu.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
        }

        public function onToggleAttached(_arg_1:MouseEvent):void
        {
            this.isOpen = (!(this.isOpen));
            if (!this.isOpen)
            {
                this.inner_menu.filters = [this.inactive];
                while (this.numChildren > 1)
                {
                    this.removeChildAt(1);
                };
                this.inner_menu.height = 42.8;
                this.inner_menu.y = 0;
                this.y = -530;
            }
            else
            {
                this.inner_menu.filters = [];
                this.reDraw();
            };
        }

        public function onScroll(_arg_1:MouseEvent):void
        {
            _arg_1.delta = (_arg_1.delta * 3);
            this.y = (this.y + _arg_1.delta);
            if (this.y < ((-521 + (-1 * this.height)) + 50))
            {
                this.y = ((-521 + (-1 * this.height)) + 50);
            };
            if (this.y >= -521)
            {
                this.y = -521;
            };
        }

        public function reDraw(_arg_1:String=""):void
        {
            var _local_3:*;
            var _local_4:*;
            while (this.numChildren > 1)
            {
                this.removeChildAt(1);
            };
            var _local_2:int;
            for each (_local_3 in ((_arg_1 != "") ? this.possiblePads : this.rootClass.world.map.currentScene.labels))
            {
                if (!((_arg_1 == "") && ((_local_3.name == "Wait") || (_local_3.name == "Blank"))))
                {
                    _local_4 = new cEntry(this.rootClass, ((_arg_1 != "") ? _local_3 : _local_3.name), _arg_1);
                    _local_4.x = 1.5;
                    _local_4.y = ((24 + (21.5 * _local_2)) - 0.5);
                    this.addChild(_local_4);
                    _local_2++;
                };
            };
            this.inner_menu.y = 0;
            this.inner_menu.height = ((_local_2 == 0) ? 47.5 : (47.5 + (21.5 * (_local_2 - 1))));
            this.y = -521;
        }


    }
}//package liteAssets.draw

