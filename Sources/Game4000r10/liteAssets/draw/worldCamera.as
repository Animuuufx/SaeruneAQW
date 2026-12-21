// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.worldCamera

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.text.TextField;
    import flash.display.DisplayObject;
    import flash.display.Shape;
    import flash.events.KeyboardEvent;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import flash.net.*;
    import flash.utils.*;
    import fl.data.*;
    import flash.filters.*;
    import fl.events.*;

    public class worldCamera extends MovieClip 
    {

        public var btnDown:MovieClip;
        public var btnExit:SimpleButton;
        public var btnLeft:MovieClip;
        public var btnReset:SimpleButton;
        public var btnRight:MovieClip;
        public var btnUp:MovieClip;
        public var btnZoomIn:SimpleButton;
        public var btnZoomOut:SimpleButton;
        public var txtInfo:TextField;
        internal var rootClass:MovieClip;
        internal var mcMask:DisplayObject;

        public function worldCamera(_arg_1:MovieClip)
        {
            this.rootClass = _arg_1;
            this.rootClass.world.myAvatar.isWorldCamera = true;
            this.rootClass.world.bitWalk = false;
            this.btnExit.addEventListener(MouseEvent.CLICK, this.onExit, false, 0, true);
            this.btnZoomIn.addEventListener(MouseEvent.CLICK, this.onZoomIn, false, 0, true);
            this.btnZoomOut.addEventListener(MouseEvent.CLICK, this.onZoomOut, false, 0, true);
            this.btnUp.addEventListener(MouseEvent.CLICK, this.onUp, false, 0, true);
            this.btnDown.addEventListener(MouseEvent.CLICK, this.onDown, false, 0, true);
            this.btnLeft.addEventListener(MouseEvent.CLICK, this.onLeft, false, 0, true);
            this.btnRight.addEventListener(MouseEvent.CLICK, this.onRight, false, 0, true);
            this.btnReset.addEventListener(MouseEvent.CLICK, this.onReset, false, 0, true);
            var _local_2:Shape = new Shape();
            _local_2.graphics.beginFill(0);
            _local_2.graphics.drawRect(0, 0, this.rootClass.world.width, this.rootClass.world.height);
            _local_2.graphics.endFill();
            this.mcMask = this.rootClass.world.addChild(_local_2);
            this.mcMask.name = "worldMask";
            this.mcMask.x = this.rootClass.world.x;
            this.mcMask.y = this.rootClass.world.y;
            this.rootClass.world.mask = this.mcMask;
            this.rootClass.ui.visible = false;
            this.rootClass.world.mouseEnabled = (this.rootClass.world.mouseChildren = false);
            this.rootClass.stage.addEventListener(MouseEvent.MOUSE_DOWN, this.onDrag, false, 0, true);
            this.rootClass.stage.addEventListener(MouseEvent.MOUSE_UP, this.onReleaseDrag, false, 0, true);
            this.rootClass.stage.addEventListener(KeyboardEvent.KEY_UP, this.onKey, false, 0, true);
            var _local_3:* = ((this.rootClass.litePreference.data.keys["World Camera's Hide"] == null) ? "" : this.rootClass.keyDict[this.rootClass.litePreference.data.keys["World Camera's Hide"]]);
            this.txtInfo.text = (('"' + _local_3) + '" to show/hide camera controls!');
        }

        public function onKey(_arg_1:KeyboardEvent):void
        {
            var _local_2:Number;
            if (_arg_1.keyCode == this.rootClass.litePreference.data.keys["World Camera's Hide"])
            {
                _local_2 = 0;
                while (_local_2 < this.numChildren)
                {
                    this.getChildAt(_local_2).visible = (!(this.getChildAt(_local_2).visible));
                    _local_2++;
                };
            };
        }

        public function onDrag(_arg_1:MouseEvent):void
        {
            this.rootClass.startDrag();
        }

        public function onReleaseDrag(_arg_1:MouseEvent):void
        {
            this.rootClass.stopDrag();
        }

        public function dispatchExit():void
        {
            this.btnExit.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
        }

        public function onExit(_arg_1:MouseEvent):void
        {
            this.rootClass.removeEventListener(KeyboardEvent.KEY_UP, this.onKey);
            this.rootClass.stage.removeEventListener(MouseEvent.MOUSE_DOWN, this.onDrag);
            this.rootClass.stage.removeEventListener(MouseEvent.MOUSE_UP, this.onReleaseDrag);
            this.rootClass.x = (this.rootClass.y = 0);
            this.rootClass.scaleX = (this.rootClass.scaleY = 1);
            this.rootClass.ui.visible = true;
            this.rootClass.world.mouseEnabled = (this.rootClass.world.mouseChildren = true);
            this.rootClass.world.myAvatar.isWorldCamera = false;
            this.rootClass.world.bitWalk = true;
            this.rootClass.world.mask = null;
            this.mcMask.parent.removeChild(this.mcMask);
            this.parent.removeChild(this);
            this.rootClass.stage.focus = null;
        }

        public function onZoomIn(_arg_1:MouseEvent):void
        {
            this.rootClass.scaleX = (this.rootClass.scaleY = (this.rootClass.scaleX = (this.rootClass.scaleX + 0.5)));
            this.rootClass.x = (this.rootClass.x - 220);
            this.rootClass.y = (this.rootClass.y - 150);
        }

        public function onZoomOut(_arg_1:MouseEvent):void
        {
            this.rootClass.scaleX = (this.rootClass.scaleY = (this.rootClass.scaleX = (this.rootClass.scaleX - 0.5)));
            this.rootClass.x = (this.rootClass.x + 220);
            this.rootClass.y = (this.rootClass.y + 150);
        }

        public function onReset(_arg_1:MouseEvent):void
        {
            this.rootClass.x = (this.rootClass.y = 0);
            this.rootClass.scaleX = (this.rootClass.scaleY = 1);
        }

        public function onUp(_arg_1:MouseEvent):void
        {
            this.rootClass.y = (this.rootClass.y + 10);
        }

        public function onLeft(_arg_1:MouseEvent):void
        {
            this.rootClass.x = (this.rootClass.x + 10);
        }

        public function onRight(_arg_1:MouseEvent):void
        {
            this.rootClass.x = (this.rootClass.x - 10);
        }

        public function onDown(_arg_1:MouseEvent):void
        {
            this.rootClass.y = (this.rootClass.y - 10);
        }


    }
}//package liteAssets.draw

