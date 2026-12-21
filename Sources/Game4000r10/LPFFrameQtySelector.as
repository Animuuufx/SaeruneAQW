// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFFrameQtySelector

package 
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.geom.Point;
    import flash.display.Sprite;
    import flash.display.DisplayObject;
    import liteAssets.mobile.QtyStepper;
    import flash.events.MouseEvent;
    import flash.geom.Rectangle;
    import flash.display.DisplayObjectContainer;
    import flash.events.Event;
    import flash.events.FocusEvent;
    import flash.events.KeyboardEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import flash.ui.*;

    public class LPFFrameQtySelector extends LPFFrame 
    {

        private static var _active:LPFFrameQtySelector;

        public var bar:MovieClip;
        public var handle:MovieClip;
        public var t1:TextField;
        public var t2:TextField;
        private var _min:int = 1;
        private var _max:int = 1;
        private var isMouseDown:Boolean = false;
        private var _p:Point = new Point();
        private var _n:Number = 0;
        private var _w:int = 0;
        private var _dx:Number = 0;
        private var _strip:Sprite;
        private var _bar:MovieClip;
        private var _hd:MovieClip;
        private var _t2:DisplayObject;
        private var _t1:TextField;
        private var _step:QtyStepper;
        private var rootClass:MovieClip;
        protected var eventType:String = "";

        public function LPFFrameQtySelector():void
        {
            visible = false;
            this._bar = this.bar;
            this._hd = this.handle;
            this._t2 = getChildByName("t2");
            this._t1 = TextField(getChildByName("t1"));
            this._w = (this._bar.width - this._hd.width);
            this.t1.restrict = "0123456789";
            this.t1.maxChars = 4;
            this._hd.buttonMode = true;
        }

        public static function commitActive():Boolean
        {
            var _local_1:LPFFrameQtySelector = _active;
            if (((((_local_1 == null) || (_local_1.stage == null)) || (!(_local_1.visible))) || (_local_1.fData == null)))
            {
                return (true);
            };
            if (_local_1.commit())
            {
                return (true);
            };
            if (_local_1.rootClass != null)
            {
                if (_local_1.rootClass.MsgBox != null)
                {
                    _local_1.rootClass.MsgBox.notify("Enter a quantity first.");
                };
                _local_1.rootClass.stage.focus = _local_1._t1;
                _local_1._t1.setSelection(0, _local_1._t1.text.length);
            };
            return (false);
        }


        private function get qty_container():*
        {
            return (MovieClip(MovieClip(parent).parent));
        }

        public function get _val():int
        {
            return (this.qty_container.iQty);
        }

        public function set _val(_arg_1:int):void
        {
            this.qty_container.iQty = _arg_1;
            this.t1.text = String(_arg_1);
        }

        public function get val():int
        {
            var _local_1:int = int(this.t1.text);
            if (getLayout().sMode == "shopBuy")
            {
                _local_1 = int((fData.iQty * Math.floor((_local_1 / fData.iQty))));
            };
            if (this._val != _local_1)
            {
                this._val = _local_1;
            };
            this._val = Math.max(Math.min(this._val, this._max), this._min);
            return (this._val);
        }

        public function set val(_arg_1:int):void
        {
            this._val = this.fit(_arg_1);
        }

        private function fit(_arg_1:int):int
        {
            var _local_2:int = _arg_1;
            if (getLayout().sMode == "shopBuy")
            {
                _local_2 = int((fData.iQty * Math.floor((_arg_1 / fData.iQty))));
            };
            return (Math.max(Math.min(_local_2, this._max), this._min));
        }

        private function stepSize():int
        {
            var _local_1:int = int(fData.iQty);
            return (((getLayout().sMode == "shopBuy") && (_local_1 > 1)) ? _local_1 : 1);
        }

        private function onStep(_arg_1:int):void
        {
            if (fData == null)
            {
                return;
            };
            this.val = (this.val + (_arg_1 * this.stepSize()));
            this.updateValues();
            this.updateHandle();
        }

        private function refreshStep():void
        {
            if (((this._step == null) || (fData == null)))
            {
                return;
            };
            var _local_1:* = (this.fit(this._max) > this._min);
            this._step.visible = _local_1;
            if (this._t2 != null)
            {
                this._t2.visible = (!(_local_1));
            };
            if (!_local_1)
            {
                return;
            };
            var _local_2:int = this.stepSize();
            this._step.refresh((this.fit((this._val - _local_2)) < this._val), (this.fit((this._val + _local_2)) > this._val), (this.fit(this._max) > this._val));
        }

        private function buildStep(_arg_1:Object):void
        {
            if (this._step != null)
            {
                this._step.destroy();
            };
            var _local_2:Number = (this._bar.x + (this._bar.width / 2));
            this._step = new QtyStepper(this, this.onStep, this.onMax);
            this._w = (this._bar.width - this._hd.width);
            if ((((!(_arg_1 == null)) && ("center" in _arg_1)) && (_arg_1.center)))
            {
                x = (x + Math.round((_local_2 - this._step.midX)));
            };
        }

        private function updateValues():void
        {
            if (this._val == this._max)
            {
                this.t1.htmlText = (("<font color='#FFFFFF'>" + this._val) + "</font>");
            }
            else
            {
                this.t1.htmlText = (("<font color='#999999'>" + this._val) + "</font>");
            };
            update({"eventType":"updateQtyValue"});
            this.refreshStep();
        }

        private function updateHandle():void
        {
            this._hd.x = Math.round((this._bar.x + (this._w * (this._val / this._max))));
        }

        private function dragTo(_arg_1:Number, _arg_2:Number):void
        {
            this._p.x = _arg_1;
            this._p.y = _arg_2;
            this._p = globalToLocal(this._p);
            this._p.x = (this._p.x - this._dx);
            this._hd.x = (this._n = Math.max(Math.min(this._p.x, (this._bar.x + this._w)), this._bar.x));
            this._n = (this._n - this._bar.x);
            this._n = (this._n / this._w);
            this.val = Math.round((this._n * this._max));
            this.updateValues();
        }

        private function beginDrag():void
        {
            this.isMouseDown = true;
            stage.addEventListener(MouseEvent.MOUSE_MOVE, this.onMove, false, 0, true);
        }

        private function onMove(_arg_1:MouseEvent):void
        {
            if (this.isMouseDown)
            {
                this.dragTo(_arg_1.stageX, _arg_1.stageY);
            };
        }

        private function onDn(_arg_1:MouseEvent):void
        {
            this._p.x = _arg_1.stageX;
            this._p.y = _arg_1.stageY;
            this._p = globalToLocal(this._p);
            this._dx = (this._p.x - this._hd.x);
            this.beginDrag();
        }

        private function onBarDn(_arg_1:MouseEvent):void
        {
            var _local_2:DisplayObject = (_arg_1.target as DisplayObject);
            if (((_local_2 == this._hd) || ((!(_local_2 == null)) && (this._hd.contains(_local_2)))))
            {
                return;
            };
            var _local_3:Rectangle = this._hd.getBounds(this._hd);
            this._dx = (_local_3.x + (_local_3.width / 2));
            this.beginDrag();
            this.dragTo(_arg_1.stageX, _arg_1.stageY);
        }

        private function onUp(_arg_1:MouseEvent):void
        {
            this.isMouseDown = false;
            if (stage != null)
            {
                stage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onMove);
            };
        }

        private function buildTouch():void
        {
            var _local_3:DisplayObjectContainer;
            if (!Mobile.active)
            {
                return;
            };
            var _local_1:Rectangle = QtyTouch.band(this._bar, this._hd, [getChildByName("t1"), getChildByName("t2")]);
            if (this._step != null)
            {
                _local_1 = this._step.trim(_local_1);
            };
            var _local_2:Rectangle = QtyTouch.strip(this._bar, _local_1);
            TouchTargets.pad(this._hd, 0, 0, _local_1);
            if (this._strip == null)
            {
                this._strip = new Sprite();
                this._strip.graphics.beginFill(0, 0);
                this._strip.graphics.drawRect(0, 0, _local_2.width, _local_2.height);
                this._strip.graphics.endFill();
                this._strip.addEventListener(MouseEvent.MOUSE_DOWN, this.onBarDn, false, 0, true);
                _local_3 = this._hd.parent;
                _local_3.addChildAt(this._strip, _local_3.getChildIndex(this._hd));
            };
            this._strip.x = _local_2.x;
            this._strip.y = _local_2.y;
        }

        private function commit():Boolean
        {
            var _local_1:Boolean = ((this._t1.text == "") || (int(this._t1.text) <= 0));
            if (!_local_1)
            {
                this.val;
            };
            this.updateValues();
            this.updateHandle();
            return (!(_local_1));
        }

        private function onChange(_arg_1:Event):void
        {
            if (((fData == null) || (this._t1.text == "")))
            {
                return;
            };
            var _local_2:int = int(this._t1.text);
            if (_local_2 > this._max)
            {
                this._val = this._max;
                this.updateValues();
            }
            else
            {
                this.qty_container.iQty = this.fit(_local_2);
                update({"eventType":"updateQtyValue"});
                this.refreshStep();
            };
            this.updateHandle();
        }

        private function onFocusOut(_arg_1:FocusEvent):void
        {
            if (fData != null)
            {
                this.commit();
            };
        }

        private function onKey(_arg_1:KeyboardEvent):void
        {
            if (((_arg_1.charCode == Keyboard.ENTER) || (_arg_1.charCode == Keyboard.ESCAPE)))
            {
                this.val;
                this.updateValues();
                this.updateHandle();
                this.rootClass.stage.focus = null;
            };
        }

        override public function fOpen(_arg_1:Object):void
        {
            visible = false;
            this.rootClass = MovieClip(stage.getChildAt(0));
            positionBy(_arg_1.r);
            if (("eventTypes" in _arg_1))
            {
                eventTypes = _arg_1.eventTypes;
            };
            if (("fData" in _arg_1))
            {
                fData = _arg_1.fData;
            };
            this.buildStep(_arg_1.r);
            getLayout().registerForEvents(this, eventTypes);
            this.fDraw();
            stage.addEventListener(MouseEvent.MOUSE_UP, this.onUp, false, 0, true);
            this._bar.addEventListener(MouseEvent.MOUSE_DOWN, this.onBarDn, false, 0, true);
            this.buildTouch();
            this._hd.addEventListener(MouseEvent.MOUSE_DOWN, this.onDn, false, 0, true);
            this.t1.addEventListener(KeyboardEvent.KEY_DOWN, this.onKey, false, 0, true);
            this._t1.addEventListener(Event.CHANGE, this.onChange, false, 0, true);
            this._t1.addEventListener(FocusEvent.FOCUS_OUT, this.onFocusOut, false, 0, true);
            _active = this;
            this.t2.addEventListener(MouseEvent.CLICK, this.onMax, false, 0, true);
        }

        private function onMax(_arg_1:MouseEvent=null):void
        {
            this.val = this._max;
            this.updateValues();
            this.updateHandle();
        }

        override public function fClose():void
        {
            this._bar.removeEventListener(MouseEvent.MOUSE_DOWN, this.onBarDn);
            if (this._strip != null)
            {
                this._strip.removeEventListener(MouseEvent.MOUSE_DOWN, this.onBarDn);
                if (this._strip.parent != null)
                {
                    this._strip.parent.removeChild(this._strip);
                };
                this._strip = null;
            };
            if (this._step != null)
            {
                this._step.destroy();
                this._step = null;
            };
            TouchTargets.unpad(this._hd);
            this._hd.removeEventListener(MouseEvent.MOUSE_DOWN, this.onDn);
            this.t1.removeEventListener(KeyboardEvent.KEY_DOWN, this.onKey);
            this._t1.removeEventListener(Event.CHANGE, this.onChange);
            this._t1.removeEventListener(FocusEvent.FOCUS_OUT, this.onFocusOut);
            if (_active == this)
            {
                _active = null;
            };
            this.t2.removeEventListener(MouseEvent.CLICK, this.onMax);
            if (stage != null)
            {
                stage.removeEventListener(MouseEvent.MOUSE_UP, this.onUp);
                stage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onMove);
            };
            getLayout().unregisterFrame(this);
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        protected function fDraw():void
        {
            if (this._step != null)
            {
                this._step.stop();
            };
            if (fData != null)
            {
                if (getLayout().sMode == "shopSell")
                {
                    this._val = (this._min = 1);
                    this._max = this.rootClass.world.maximumShopSells(fData);
                }
                else
                {
                    this._val = (this._min = fData.iQty);
                    this._max = this.rootClass.world.maximumShopBuys(fData);
                };
                this.val;
                this.updateValues();
                this.updateHandle();
                this.t2.htmlText = (("<font color='#FFFFFF'>" + this._max) + "</font>");
                visible = true;
            }
            else
            {
                visible = false;
            };
        }

        override public function notify(_arg_1:Object):void
        {
            if (_arg_1.eventType == "listItemASel")
            {
                if ((("fData" in _arg_1) && (_arg_1.fData.hasOwnProperty("iSel"))))
                {
                    if (this.rootClass.ui.mcPopup.currentLabel == "EnhShop")
                    {
                        return;
                    };
                    if (((getLayout().sMode == "shopBuy") && ((this.rootClass.world.maximumShopBuys(_arg_1.fData.iSel) < 2) || ((_arg_1.fData.iSel.bCoins == 1) && (_arg_1.fData.iSel.iCost > 0)))))
                    {
                        fData = null;
                    }
                    else
                    {
                        if (((getLayout().sMode == "shopSell") && (this.rootClass.world.maximumShopSells(_arg_1.fData.iSel) < 2)))
                        {
                            fData = null;
                        }
                        else
                        {
                            fData = _arg_1.fData.iSel;
                        };
                    };
                };
                this.fDraw();
            };
        }


    }
}//package 

