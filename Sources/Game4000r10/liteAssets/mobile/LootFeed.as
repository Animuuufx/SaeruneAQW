// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.mobile.LootFeed

package liteAssets.mobile
{
    import flash.display.Sprite;
    import flash.filters.DropShadowFilter;
    import flash.filters.GlowFilter;
    import flash.display.MovieClip;
    import flash.display.DisplayObjectContainer;
    import flash.geom.Rectangle;
    import flash.display.Shape;
    import flash.text.TextField;
    import flash.display.DisplayObject;
    import flash.display.Graphics;
    import flash.geom.Matrix;
    import flash.events.Event;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import liteAssets.draw.*;
    import flash.utils.*;
    import flash.filters.*;

    public class LootFeed extends Sprite 
    {

        private static const ROW_H:int = 30;
        private static const GAP:int = 4;
        private static const SLOT:int = 26;
        private static const MAX_ROWS:int = 5;
        private static const IN_MS:int = 220;
        private static const HOLD_MS:int = 3500;
        private static const OUT_MS:int = 320;
        private static const POP_MS:int = 220;
        private static const SLIDE:int = 46;
        private static const EDGE:int = 10;
        private static const STAGE_W:int = 960;
        private static const DEFAULT_BOTTOM:int = 330;
        private static const TEXT_SHADOW:DropShadowFilter = new DropShadowFilter(1, 90, 0, 0.9, 2, 2, 2, 1);
        private static const POP_GLOW:GlowFilter = new GlowFilter(16766282, 0.8, 8, 8, 2, 1);
        private static var inst:LootFeed;

        private var g:MovieClip;
        private var rows:Array = [];

        public function LootFeed(_arg_1:MovieClip)
        {
            this.g = _arg_1;
            mouseEnabled = false;
            mouseChildren = false;
        }

        public static function push(_arg_1:MovieClip, _arg_2:Object, _arg_3:int):void
        {
            var _local_4:DisplayObjectContainer;
            var _local_5:int;
            if ((((_arg_1 == null) || (_arg_2 == null)) || (_arg_1.ui == null)))
            {
                return;
            };
            if (_arg_3 < 1)
            {
                _arg_3 = 1;
            };
            try
            {
                if (((inst == null) || (inst.parent == null)))
                {
                    inst = new LootFeed(_arg_1);
                    _local_4 = (_arg_1.ui as DisplayObjectContainer);
                    _local_5 = _local_4.numChildren;
                    try
                    {
                        _local_5 = _local_4.getChildIndex(_arg_1.ui.mcPopup);
                    }
                    catch(e1:Error)
                    {
                    };
                    _local_4.addChildAt(inst, _local_5);
                };
                inst.add(_arg_2, _arg_3);
            }
            catch(e:Error)
            {
            };
        }

        public static function clear():void
        {
            if (inst == null)
            {
                return;
            };
            inst.dispose();
            inst = null;
        }


        private function bottomY():Number
        {
            var _local_3:Rectangle;
            var _local_1:Array = MobileHUD.zones();
            var _local_2:Number = -1;
            for each (_local_3 in _local_1)
            {
                if ((_local_3.x + (_local_3.width / 2)) > (STAGE_W / 2))
                {
                    _local_2 = ((_local_2 < 0) ? _local_3.y : Math.min(_local_2, _local_3.y));
                };
            };
            return ((_local_2 > 0) ? (_local_2 - 8) : DEFAULT_BOTTOM);
        }

        private function add(_arg_1:Object, _arg_2:int):void
        {
            var _local_4:Object;
            var _local_5:Object;
            var _local_6:int;
            var _local_7:int;
            var _local_3:String = String(_arg_1.ItemID);
            for each (_local_4 in this.rows)
            {
                if (((_local_4.id == _local_3) && (!(_local_4.state == "out"))))
                {
                    _local_4.qty = (_local_4.qty + _arg_2);
                    this.setText(_local_4);
                    if (_local_4.state == "hold")
                    {
                        _local_4.t0 = getTimer();
                    };
                    _local_4.pop = getTimer();
                    return;
                };
            };
            _local_5 = this.build(_arg_1, _arg_2);
            this.rows.push(_local_5);
            _local_6 = 0;
            _local_7 = (this.rows.length - 1);
            while (_local_7 >= 0)
            {
                if (this.rows[_local_7].state != "out")
                {
                    if (++_local_6 > MAX_ROWS)
                    {
                        this.startOut(this.rows[_local_7]);
                    };
                };
                _local_7--;
            };
            this.layout(true);
            if (!hasEventListener(Event.ENTER_FRAME))
            {
                addEventListener(Event.ENTER_FRAME, this.onFrame, false, 0, true);
            };
        }

        private function build(item:Object, qty:int):Object
        {
            var s:Sprite = new Sprite();
            var plate:Shape = new Shape();
            s.addChild(plate);
            var q:TextField = MailArt.tf(12, 12432806, true);
            q.filters = [TEXT_SHADOW];
            s.addChild(q);
            var n:TextField = MailArt.tf(13, DropSlot.nameColor(item), true);
            n.filters = [TEXT_SHADOW];
            s.addChild(n);
            var slot:Shape = new Shape();
            s.addChild(slot);
            var ic:DisplayObject;
            try
            {
                ic = DropSlot.icon(this.g, item);
            }
            catch(e:Error)
            {
                ic = null;
            };
            if (ic != null)
            {
                s.addChild(ic);
            };
            addChild(s);
            var row:Object = {
                "id":String(item.ItemID),
                "name":String(item.sName),
                "qty":qty,
                "sprite":s,
                "plate":plate,
                "qTf":q,
                "nTf":n,
                "slot":slot,
                "icon":ic,
                "state":"in",
                "t0":getTimer(),
                "pop":0,
                "y":-1,
                "w":0
            };
            this.setText(row);
            s.alpha = 0;
            return (row);
        }

        private function setText(_arg_1:Object):void
        {
            var _local_4:int;
            var _local_6:int;
            var _local_10:DisplayObject;
            var _local_11:Rectangle;
            var _local_12:Number;
            var _local_2:TextField = _arg_1.qTf;
            var _local_3:TextField = _arg_1.nTf;
            _local_2.text = ("x" + _arg_1.qty);
            _local_3.text = _arg_1.name;
            MailArt.fit(_local_3, 220);
            _local_4 = ((((((12 + Math.round(_local_2.width)) + 4) + Math.round(_local_3.width)) + 8) + SLOT) + 6);
            _arg_1.w = _local_4;
            var _local_5:Sprite = _arg_1.sprite;
            _local_6 = -(_local_4);
            _local_2.scaleX = (_local_2.scaleY = 1);
            _local_2.x = (_local_6 + 12);
            _local_2.y = Math.round(((ROW_H - _local_2.height) / 2));
            _arg_1.qx = _local_2.x;
            _arg_1.qy = _local_2.y;
            _arg_1.qw = _local_2.width;
            _arg_1.qh = _local_2.height;
            _local_3.x = ((_local_2.x + Math.round(_local_2.width)) + 4);
            _local_3.y = Math.round(((ROW_H - _local_3.height) / 2));
            var _local_7:int = (-(SLOT) - 4);
            var _local_8:int = int(Math.round(((ROW_H - SLOT) / 2)));
            this.drawPlate(Shape(_arg_1.plate).graphics, _local_6, _local_4);
            var _local_9:Graphics = Shape(_arg_1.slot).graphics;
            _local_9.clear();
            _local_9.lineStyle(1, 13145646, 0.9, true);
            _local_9.beginFill(723723, 0.9);
            _local_9.drawRoundRect(_local_7, _local_8, SLOT, SLOT, 6, 6);
            _local_9.endFill();
            _local_10 = _arg_1.icon;
            if (_local_10 != null)
            {
                _local_10.scaleX = (_local_10.scaleY = 1);
                _local_11 = _local_10.getBounds(_local_10);
                if (((_local_11.width > 0) && (_local_11.height > 0)))
                {
                    _local_12 = Math.min(((SLOT - 6) / _local_11.width), ((SLOT - 6) / _local_11.height));
                    _local_10.scaleX = (_local_10.scaleY = _local_12);
                    _local_10.x = ((_local_7 + (SLOT / 2)) - ((_local_11.x + (_local_11.width / 2)) * _local_12));
                    _local_10.y = ((_local_8 + (SLOT / 2)) - ((_local_11.y + (_local_11.height / 2)) * _local_12));
                };
            };
        }

        private function drawPlate(_arg_1:Graphics, _arg_2:int, _arg_3:int):void
        {
            _arg_1.clear();
            var _local_4:Matrix = new Matrix();
            _local_4.createGradientBox(_arg_3, ROW_H, 0, _arg_2, 0);
            _arg_1.lineStyle(1, 13145646, 0.55, true);
            _arg_1.beginGradientFill(GradientType.LINEAR, [921102, 0x1C1C1C], [0.55, 0.9], [0, 200], _local_4);
            _arg_1.moveTo((_arg_2 + 10), 0);
            _arg_1.lineTo(0, 0);
            _arg_1.lineTo(0, ROW_H);
            _arg_1.lineTo((_arg_2 + 10), ROW_H);
            _arg_1.lineTo(_arg_2, (ROW_H / 2));
            _arg_1.lineTo((_arg_2 + 10), 0);
            _arg_1.endFill();
        }

        private function startOut(_arg_1:Object):void
        {
            if (_arg_1.state == "out")
            {
                return;
            };
            _arg_1.state = "out";
            _arg_1.t0 = getTimer();
        }

        private function layout(_arg_1:Boolean):void
        {
            var _local_5:Object;
            var _local_2:Number = this.bottomY();
            var _local_3:Number = (_local_2 - ROW_H);
            var _local_4:int = (this.rows.length - 1);
            while (_local_4 >= 0)
            {
                _local_5 = this.rows[_local_4];
                if (_local_5.state != "out")
                {
                    _local_5.ty = _local_3;
                    if (((_arg_1) && (_local_5.y < 0)))
                    {
                        _local_5.y = _local_3;
                    };
                    _local_3 = (_local_3 - (ROW_H + GAP));
                };
                _local_4--;
            };
        }

        private function onFrame(_arg_1:Event):void
        {
            var _local_5:Object;
            var _local_6:Sprite;
            var _local_7:int;
            var _local_8:Number;
            var _local_9:Number;
            var _local_10:Number;
            var _local_11:Number;
            var _local_12:Number;
            var _local_13:Number;
            var _local_2:int = getTimer();
            var _local_3:Array = [];
            var _local_4:Boolean;
            for each (_local_5 in this.rows)
            {
                _local_6 = _local_5.sprite;
                _local_7 = (_local_2 - _local_5.t0);
                _local_8 = 0;
                if (_local_5.state == "in")
                {
                    _local_10 = Math.min(1, (_local_7 / IN_MS));
                    _local_11 = (1 - Math.pow((1 - _local_10), 3));
                    _local_6.alpha = _local_11;
                    _local_8 = (SLIDE * (1 - _local_11));
                    if (_local_10 >= 1)
                    {
                        _local_5.state = "hold";
                        _local_5.t0 = _local_2;
                    };
                }
                else
                {
                    if (_local_5.state == "hold")
                    {
                        _local_6.alpha = 1;
                        if (_local_7 >= HOLD_MS)
                        {
                            this.startOut(_local_5);
                        };
                    }
                    else
                    {
                        _local_12 = Math.min(1, (_local_7 / OUT_MS));
                        _local_6.alpha = (1 - _local_12);
                        _local_8 = (((SLIDE * 0.7) * _local_12) * _local_12);
                        if (_local_12 >= 1)
                        {
                            if (_local_6.parent != null)
                            {
                                _local_6.parent.removeChild(_local_6);
                            };
                            _local_4 = true;
                            continue;
                        };
                    };
                };
                if (_local_5.ty != null)
                {
                    _local_5.y = (_local_5.y + ((Number(_local_5.ty) - _local_5.y) * 0.3));
                };
                _local_6.x = ((STAGE_W - EDGE) + _local_8);
                _local_6.y = Math.round(_local_5.y);
                _local_9 = ((_local_5.pop > 0) ? ((_local_2 - _local_5.pop) / POP_MS) : 1);
                if (_local_9 < 1)
                {
                    _local_13 = (1 + (0.35 * Math.sin((_local_9 * Math.PI))));
                    TextField(_local_5.qTf).scaleX = (TextField(_local_5.qTf).scaleY = _local_13);
                    TextField(_local_5.qTf).x = (_local_5.qx - ((_local_5.qw * (_local_13 - 1)) / 2));
                    TextField(_local_5.qTf).y = (_local_5.qy - ((_local_5.qh * (_local_13 - 1)) / 2));
                    POP_GLOW.alpha = (0.8 * (1 - _local_9));
                    TextField(_local_5.qTf).filters = [TEXT_SHADOW, POP_GLOW];
                }
                else
                {
                    if (_local_5.pop > 0)
                    {
                        TextField(_local_5.qTf).scaleX = (TextField(_local_5.qTf).scaleY = 1);
                        TextField(_local_5.qTf).x = _local_5.qx;
                        TextField(_local_5.qTf).y = _local_5.qy;
                        TextField(_local_5.qTf).filters = [TEXT_SHADOW];
                        _local_5.pop = 0;
                    };
                };
                _local_3.push(_local_5);
            };
            this.rows = _local_3;
            if (_local_4)
            {
                this.layout(false);
            };
            if (this.rows.length == 0)
            {
                this.dispose();
            };
        }

        private function dispose():void
        {
            removeEventListener(Event.ENTER_FRAME, this.onFrame);
            while (numChildren > 0)
            {
                removeChildAt(0);
            };
            this.rows = [];
            if (parent != null)
            {
                parent.removeChild(this);
            };
            if (inst == this)
            {
                inst = null;
            };
        }


    }
}//package liteAssets.mobile

