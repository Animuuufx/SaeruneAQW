// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.BoostTray

package liteAssets.draw
{
    import flash.display.Sprite;
    import flash.display.MovieClip;
    import flash.display.Shape;
    import flash.display.DisplayObject;
    import flash.display.Graphics;
    import flash.geom.Rectangle;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.display.*;
    import flash.events.*;
    import flash.utils.*;

    public class BoostTray extends Sprite 
    {

        private static const PAD:int = 7;
        private static const GAP:int = 3;
        private static const HW:int = 26;
        private static const HH:int = 11;
        private static const RAD:int = 8;
        private static const ANIM_MS:int = 260;
        private static const BANDS:Array = [0x171717, 5262150, 4407098, 6445910, 0x151515, 0x262626];
        private static const HOMES:Array = [["mcPartyFrame", "posParty", 110.85], ["playerAuras", "posAurasP", 100]];

        private var g:MovieClip;
        private var p:MovieClip;
        private var tab:Shape = new Shape();
        private var icons:Sprite = new Sprite();
        private var clip:Shape = new Shape();
        private var arrow:Sprite = new Sprite();
        private var chev:Shape = new Shape();
        private var open:Boolean = true;
        private var k:Number = 1;
        private var last:int;
        private var joinY:int;
        private var fullBot:int;
        private var L:int;
        private var R:int;
        private var aligned:Boolean;

        public function BoostTray(_arg_1:MovieClip, _arg_2:MovieClip)
        {
            var _local_4:DisplayObject;
            var _local_5:Graphics;
            var _local_6:Graphics;
            super();
            this.g = _arg_1;
            this.p = _arg_2;
            name = "boostTray";
            addEventListener(MouseEvent.CLICK, this.onSwallow, false, 0, true);
            try
            {
                this.open = (!(this.g.litePreference.data.bBoostsHidden == true));
            }
            catch(e:Error)
            {
            };
            this.k = ((this.open) ? 1 : 0);
            var _local_3:int = this.p.numChildren;
            for each (_local_4 in this.list())
            {
                _local_3 = Math.min(_local_3, this.p.getChildIndex(_local_4));
            };
            this.p.addChildAt(this, _local_3);
            addChild(this.tab);
            addChild(this.icons);
            addChild(this.clip);
            this.icons.mask = this.clip;
            for each (_local_4 in this.list())
            {
                this.icons.addChild(_local_4);
            };
            _local_5 = this.arrow.graphics;
            _local_5.beginFill(0, 0);
            _local_5.drawRect(-17, -10, 34, 22);
            _local_5.endFill();
            _local_6 = this.chev.graphics;
            _local_6.lineStyle(2, 14272931, 1, true, LineScaleMode.NORMAL, CapsStyle.ROUND, JointStyle.ROUND);
            _local_6.moveTo(-4, 2);
            _local_6.lineTo(0, -2);
            _local_6.lineTo(4, 2);
            this.chev.alpha = 0.8;
            this.arrow.addChild(this.chev);
            this.arrow.buttonMode = true;
            this.arrow.mouseChildren = false;
            this.arrow.addEventListener(MouseEvent.CLICK, this.onToggle, false, 0, true);
            this.arrow.addEventListener(MouseEvent.ROLL_OVER, this.onOver, false, 0, true);
            this.arrow.addEventListener(MouseEvent.ROLL_OUT, this.onOut, false, 0, true);
            addChild(this.arrow);
        }

        public static function layout(_arg_1:MovieClip):void
        {
            var _local_2:MovieClip;
            var _local_3:BoostTray;
            try
            {
                _local_2 = _arg_1.ui.mcPortrait;
                if (_local_2.SP == null)
                {
                    return;
                };
                _local_3 = (_local_2.getChildByName("boostTray") as BoostTray);
                if (_local_3 == null)
                {
                    _local_3 = new BoostTray(_arg_1, _local_2);
                };
                _local_3.arrange();
            }
            catch(e:Error)
            {
            };
        }


        private function list():Array
        {
            var _local_2:DisplayObject;
            var _local_1:Array = [];
            for each (_local_2 in [this.p.iconBoostXP, this.p.iconBoostG, this.p.iconBoostRep, this.p.iconBoostCP])
            {
                if (_local_2 != null)
                {
                    _local_1.push(_local_2);
                };
            };
            return (_local_1);
        }

        public function arrange():void
        {
            var _local_8:MovieClip;
            var _local_13:Rectangle;
            var _local_1:MovieClip = this.p.SP;
            var _local_2:Rectangle = ((_local_1.numChildren > 0) ? _local_1.getChildAt(0) : _local_1).getBounds(this.p);
            this.joinY = (Math.round(_local_2.bottom) + 6);
            var _local_3:int = (Math.round(_local_2.x) - 3);
            var _local_4:int = (Math.round(_local_2.right) + 7);
            var _local_5:Array = [];
            var _local_6:Array = [];
            var _local_7:int = -(GAP);
            for each (_local_8 in this.list())
            {
                if (_local_8.visible)
                {
                    _local_13 = ((_local_8.numChildren > 0) ? _local_8.getChildAt(0) : _local_8).getBounds(this.icons);
                    _local_5.push(_local_8);
                    _local_6.push(_local_13);
                    _local_7 = (_local_7 + (Math.round(_local_13.width) + GAP));
                };
            };
            visible = (_local_5.length > 0);
            if (!visible)
            {
                this.push(0);
                return;
            };
            var _local_9:int = (_local_7 + (PAD * 2));
            this.L = Math.round((((_local_3 + _local_4) - _local_9) / 2));
            this.R = (this.L + _local_9);
            this.aligned = (this.R > (_local_4 - 6));
            if (this.aligned)
            {
                this.R = _local_4;
                this.L = (this.R - _local_9);
            };
            var _local_10:int = (this.L + PAD);
            var _local_11:int = (this.joinY + 3);
            var _local_12:int;
            while (_local_12 < _local_5.length)
            {
                _local_13 = _local_6[_local_12];
                _local_5[_local_12].x = (_local_5[_local_12].x + (_local_10 - _local_13.x));
                _local_5[_local_12].y = (_local_5[_local_12].y + (_local_11 - _local_13.y));
                _local_10 = (_local_10 + (Math.round(_local_13.width) + GAP));
                _local_12++;
            };
            this.fullBot = (_local_11 + 32);
            this.draw();
        }

        private function rect(_arg_1:Graphics, _arg_2:uint, _arg_3:Number, _arg_4:Number, _arg_5:Number, _arg_6:Number, _arg_7:Number):void
        {
            if (((_arg_5 <= 0) || (_arg_6 <= 0)))
            {
                return;
            };
            _arg_7 = Math.max(0, Math.min(_arg_7, _arg_6, (_arg_5 / 2)));
            _arg_1.beginFill(_arg_2);
            _arg_1.moveTo(_arg_3, _arg_4);
            _arg_1.lineTo((_arg_3 + _arg_5), _arg_4);
            _arg_1.lineTo((_arg_3 + _arg_5), ((_arg_4 + _arg_6) - _arg_7));
            if (_arg_7 > 0)
            {
                _arg_1.curveTo((_arg_3 + _arg_5), (_arg_4 + _arg_6), ((_arg_3 + _arg_5) - _arg_7), (_arg_4 + _arg_6));
            };
            _arg_1.lineTo((_arg_3 + _arg_7), (_arg_4 + _arg_6));
            if (_arg_7 > 0)
            {
                _arg_1.curveTo(_arg_3, (_arg_4 + _arg_6), _arg_3, ((_arg_4 + _arg_6) - _arg_7));
            };
            _arg_1.lineTo(_arg_3, _arg_4);
            _arg_1.endFill();
        }

        private function draw():void
        {
            var _local_8:uint;
            var _local_9:int;
            var _local_1:Number = ((this.k * this.k) * (3 - (2 * this.k)));
            var _local_2:int = Math.round((this.joinY + ((this.fullBot - this.joinY) * _local_1)));
            var _local_3:int = int(Math.round((((this.L + this.R) - HW) / 2)));
            var _local_4:Boolean = ((this.aligned) && ((_local_2 - RAD) > this.joinY));
            var _local_5:Graphics = this.tab.graphics;
            _local_5.clear();
            var _local_6:int;
            while (_local_6 < BANDS.length)
            {
                _local_8 = BANDS[_local_6];
                _local_9 = ((this.joinY - 1) - Math.min(_local_6, 4));
                if (_local_2 > this.joinY)
                {
                    this.rect(_local_5, _local_8, (this.L + _local_6), _local_9, ((this.R - this.L) - (2 * _local_6)), ((_local_2 - _local_6) - _local_9), Math.min((RAD - _local_6), (_local_2 - this.joinY)));
                };
                if (_local_4)
                {
                    this.rect(_local_5, _local_8, (this.R - 7), (this.joinY - 9), (7 - _local_6), (((_local_2 - RAD) - this.joinY) + 9), 0);
                };
                this.rect(_local_5, _local_8, (_local_3 + _local_6), ((_local_2 - 1) - Math.min(_local_6, 4)), (HW - (2 * _local_6)), (((HH + 1) + Math.min(_local_6, 4)) - _local_6), (5 - _local_6));
                _local_6++;
            };
            var _local_7:Graphics = this.clip.graphics;
            _local_7.clear();
            _local_7.beginFill(0);
            _local_7.drawRect((this.L + 5), (this.joinY - 1), ((this.R - this.L) - 10), Math.max(0, ((_local_2 - 4) - this.joinY)));
            _local_7.endFill();
            this.icons.y = (_local_2 - this.fullBot);
            this.icons.mouseChildren = (this.k >= 1);
            this.arrow.x = (_local_3 + (HW / 2));
            this.arrow.y = (_local_2 + 2);
            this.arrow.rotation = (180 * (1 - _local_1));
            this.push((this.p.y + (((_local_2 + HH) + 3) * this.p.scaleY)));
        }

        private function push(_arg_1:Number):void
        {
            var _local_2:MovieClip;
            var _local_3:Array;
            var _local_4:DisplayObject;
            try
            {
                _local_2 = this.g.ui;
                for each (_local_3 in HOMES)
                {
                    _local_4 = _local_2.getChildByName(_local_3[0]);
                    if (!((_local_4 == null) || (!(this.g.litePreference.data[_local_3[1]] == null))))
                    {
                        _local_4.y = Math.max(_local_3[2], _arg_1);
                    };
                };
            }
            catch(e:Error)
            {
            };
        }

        private function onToggle(_arg_1:MouseEvent):void
        {
            this.open = (!(this.open));
            try
            {
                this.g.litePreference.data.bBoostsHidden = (!(this.open));
                this.g.litePreference.flush();
            }
            catch(err:Error)
            {
            };
            this.last = getTimer();
            addEventListener(Event.ENTER_FRAME, this.onFrame, false, 0, true);
        }

        private function onFrame(_arg_1:Event):void
        {
            var _local_2:int = getTimer();
            var _local_3:Number = ((_local_2 - this.last) / ANIM_MS);
            this.last = _local_2;
            this.k = ((this.open) ? Math.min(1, (this.k + _local_3)) : Math.max(0, (this.k - _local_3)));
            this.draw();
            if (this.k == ((this.open) ? 1 : 0))
            {
                removeEventListener(Event.ENTER_FRAME, this.onFrame);
            };
        }

        private function onSwallow(_arg_1:MouseEvent):void
        {
            _arg_1.stopPropagation();
        }

        private function onOver(_arg_1:MouseEvent):void
        {
            this.chev.alpha = 1;
        }

        private function onOut(_arg_1:MouseEvent):void
        {
            this.chev.alpha = 0.8;
        }


    }
}//package liteAssets.draw

