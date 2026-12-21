// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.mcQFrame_bg_547

package spider_fla
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.geom.Point;
    import flash.geom.Rectangle;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.system.*;
    import flash.text.*;
    import flash.net.*;
    import flash.ui.*;
    import flash.media.*;
    import flash.utils.*;
    import flash.filters.*;
    import flash.external.*;
    import flash.accessibility.*;
    import flash.errors.*;
    import flash.net.drm.*;
    import flash.text.ime.*;

    public dynamic class mcQFrame_bg_547 extends MovieClip 
    {

        public var bg:MovieClip;
        public var bl1:MovieClip;
        public var br1:MovieClip;
        public var btnClose:SimpleButton;
        public var btnPin:SimpleButton;
        public var btnTry:SimpleButton;
        public var btnWiki:SimpleButton;
        public var fx:MovieClip;
        public var tl1:MovieClip;
        public var tl2:MovieClip;
        public var tl3:MovieClip;
        public var tr1:MovieClip;
        public var tr2:MovieClip;
        public var tr3:MovieClip;

        public function mcQFrame_bg_547()
        {
            addFrameScript(0, this.frame1);
        }

        public function buildBounds():void
        {
            this.boundsOK = true;
            var _local_1:Array = (this.tl = [{
                "mc":this.tl1,
                "dx":0,
                "dy":0
            }, {
                "mc":this.tl2,
                "dx":0,
                "dy":0
            }, {
                "mc":this.tl3,
                "dx":0,
                "dy":0
            }]);
            var _local_2:Array = (this.tr = [{
                "mc":this.tl1,
                "dx":0,
                "dy":0
            }, {
                "mc":this.tr2,
                "dx":0,
                "dy":0
            }, {
                "mc":this.tr3,
                "dx":0,
                "dy":0
            }, {
                "mc":this.btnClose,
                "dx":0,
                "dy":0
            }]);
            var _local_3:Array = (this.bl = [{
                "mc":this.bl1,
                "dx":0,
                "dy":0
            }]);
            var _local_4:Array = (this.br = [{
                "mc":this.br1,
                "dx":0,
                "dy":0
            }]);
            var _local_5:int;
            var _local_6:Object = {};
            var _local_7:Point = new Point();
            var _local_8:Point = new Point();
            var _local_9:Rectangle = (this.bgA = this.bg.getBounds(this));
            _local_5 = 0;
            while (_local_5 < _local_1.length)
            {
                _local_6 = _local_1[_local_5];
                _local_7 = _local_9.topLeft;
                _local_6.dx = (_local_7.x - _local_6.mc.x);
                _local_6.dy = (_local_7.y - _local_6.mc.y);
                _local_5++;
            };
            _local_5 = 0;
            while (_local_5 < _local_2.length)
            {
                _local_6 = _local_2[_local_5];
                _local_7 = _local_9.topLeft;
                _local_7.x = (_local_7.x + _local_9.width);
                _local_6.dx = (_local_7.x - _local_6.mc.x);
                _local_6.dy = (_local_7.y - _local_6.mc.y);
                _local_5++;
            };
            _local_5 = 0;
            while (_local_5 < _local_3.length)
            {
                _local_6 = _local_3[_local_5];
                _local_7 = _local_9.topLeft;
                _local_7.y = (_local_7.y + _local_9.height);
                _local_6.dx = (_local_7.x - _local_6.mc.x);
                _local_6.dy = (_local_7.y - _local_6.mc.y);
                _local_5++;
            };
            _local_5 = 0;
            while (_local_5 < _local_4.length)
            {
                _local_6 = _local_4[_local_5];
                _local_7 = _local_9.bottomRight;
                _local_6.dx = (_local_7.x - _local_6.mc.x);
                _local_6.dy = (_local_7.y - _local_6.mc.y);
                _local_5++;
            };
        }

        public function resizeTo(_arg_1:int, _arg_2:int, _arg_3:int=0):void
        {
            if (!("boundsOK" in this))
            {
                this.buildBounds();
            };
            var _local_4:Array = this.tl;
            var _local_5:Array = this.tr;
            var _local_6:Array = this.bl;
            var _local_7:Array = this.br;
            var _local_8:int;
            var _local_9:Object = {};
            var _local_10:Point = new Point();
            var _local_11:Point = new Point();
            var _local_12:Rectangle = this.bgA;
            this.bg.width = _arg_1;
            this.bg.height = _arg_2;
            this.bg.x = (_local_12.topLeft.x + Math.round((this.bg.width / 2)));
            this.bg.y = (_local_12.topLeft.y + Math.round((this.bg.height / 2)));
            var _local_13:Rectangle = this.bg.getBounds(this);
            _local_8 = 0;
            while (_local_8 < _local_4.length)
            {
                _local_9 = _local_4[_local_8];
                _local_11 = _local_13.topLeft;
                _local_9.mc.x = (_local_11.x - _local_9.dx);
                _local_9.mc.y = (_local_11.y - _local_9.dy);
                _local_8++;
            };
            _local_8 = 0;
            while (_local_8 < _local_5.length)
            {
                _local_9 = _local_5[_local_8];
                _local_11 = _local_13.topLeft;
                _local_11.x = (_local_11.x + _local_13.width);
                _local_9.mc.x = (_local_11.x - _local_9.dx);
                _local_9.mc.y = (_local_11.y - _local_9.dy);
                _local_8++;
            };
            _local_8 = 0;
            while (_local_8 < _local_6.length)
            {
                _local_9 = _local_6[_local_8];
                _local_11 = _local_13.topLeft;
                _local_11.y = (_local_11.y + _local_13.height);
                _local_9.mc.x = (_local_11.x - _local_9.dx);
                _local_9.mc.y = (_local_11.y - _local_9.dy);
                _local_8++;
            };
            _local_8 = 0;
            while (_local_8 < _local_7.length)
            {
                _local_9 = _local_7[_local_8];
                _local_11 = _local_13.bottomRight;
                _local_9.mc.x = (_local_11.x - _local_9.dx);
                _local_9.mc.y = (_local_11.y - _local_9.dy);
                _local_8++;
            };
            this.fx.y = 110;
        }

        internal function frame1():*
        {
        }


    }
}//package spider_fla

