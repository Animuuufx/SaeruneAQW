// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFFrameCheapBuySell

package 
{
    import flash.display.MovieClip;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;

    public class LPFFrameCheapBuySell extends LPFFrame 
    {

        public var btnBuy:MovieClip;
        public var btnSell:MovieClip;
        private var rootClass:MovieClip;
        protected var eventType:String = "";

        public function LPFFrameCheapBuySell():void
        {
            this.btnBuy.addEventListener(MouseEvent.CLICK, this.onBtnBuyClick, false, 0, true);
            this.btnBuy.addEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver, false, 0, true);
            this.btnBuy.addEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut, false, 0, true);
            this.btnSell.addEventListener(MouseEvent.CLICK, this.onBtnSellClick, false, 0, true);
            this.btnSell.addEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver, false, 0, true);
            this.btnSell.addEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut, false, 0, true);
            this.btnBuy.buttonMode = true;
            this.btnSell.buttonMode = true;
            this.btnBuy.sel = (this.btnBuy.bg2.visible = (this.btnBuy.bg3.visible = false));
            this.btnSell.sel = (this.btnSell.bg2.visible = (this.btnSell.bg3.visible = false));
        }

        override public function fOpen(_arg_1:Object):void
        {
            this.rootClass = MovieClip(stage.getChildAt(0));
            positionBy(_arg_1.r);
            if (("eventType" in _arg_1))
            {
                this.eventType = _arg_1.eventType;
            };
            if (("openOn" in _arg_1))
            {
                if (_arg_1.openOn == "shopBuy")
                {
                    this.select(this.btnBuy);
                };
                if (_arg_1.openOn == "shopSell")
                {
                    this.select(this.btnSell);
                };
            };
        }

        override public function fClose():void
        {
            this.btnBuy.removeEventListener(MouseEvent.CLICK, this.onBtnBuyClick);
            this.btnBuy.removeEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver);
            this.btnBuy.removeEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut);
            this.btnSell.removeEventListener(MouseEvent.CLICK, this.onBtnSellClick);
            this.btnSell.removeEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver);
            this.btnSell.removeEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut);
            getLayout().unregisterFrame(this);
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        protected function fDraw():void
        {
        }

        override public function notify(_arg_1:Object):void
        {
        }

        private function onBtnSellClick(_arg_1:MouseEvent):void
        {
            if (!this.btnSell.sel)
            {
                this.rootClass.mixer.playSound("Click");
                this.unselect(this.btnBuy);
                this.select(this.btnSell);
                update({
                    "eventType":this.eventType,
                    "sModeBroadcast":"shopSell"
                });
            };
        }

        private function onBtnBuyClick(_arg_1:MouseEvent):void
        {
            if (!this.btnBuy.sel)
            {
                this.rootClass.mixer.playSound("Click");
                this.unselect(this.btnSell);
                this.select(this.btnBuy);
                update({
                    "eventType":this.eventType,
                    "sModeBroadcast":"shopBuy"
                });
            };
        }

        private function onMouseOver(_arg_1:MouseEvent):void
        {
            var _local_2:MovieClip = (_arg_1.currentTarget as MovieClip);
            if (!_local_2.sel)
            {
                _local_2.bg2.visible = true;
            };
        }

        private function onMouseOut(_arg_1:MouseEvent):void
        {
            var _local_2:MovieClip = (_arg_1.currentTarget as MovieClip);
            if (!_local_2.sel)
            {
                _local_2.bg2.visible = false;
            };
        }

        private function select(_arg_1:MovieClip):void
        {
            _arg_1.sel = true;
            _arg_1.bg2.visible = false;
            _arg_1.bg3.visible = true;
            setChildIndex(_arg_1, 1);
        }

        private function unselect(_arg_1:MovieClip):void
        {
            _arg_1.sel = false;
            _arg_1.bg2.visible = false;
            _arg_1.bg3.visible = false;
            setChildIndex(_arg_1, 0);
        }


    }
}//package 

