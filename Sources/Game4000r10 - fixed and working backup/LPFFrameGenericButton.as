// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//LPFFrameGenericButton

package 
{
    import flash.display.SimpleButton;
    import flash.text.TextField;
    import flash.display.MovieClip;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;

    public class LPFFrameGenericButton extends LPFFrame 
    {

        public var btn1:SimpleButton;
        public var btn2:SimpleButton;
        public var t1:TextField;
        public var t2:TextField;
        private var rootClass:MovieClip;
        protected var eventType:String = "";

        public function LPFFrameGenericButton():void
        {
            this.t1.mouseEnabled = false;
            this.t2.mouseEnabled = false;
            addEventListener(MouseEvent.CLICK, this.onBtnClick, false, 0, true);
        }

        override public function fOpen(_arg_1:Object):void
        {
            this.rootClass = MovieClip(stage.getChildAt(0));
            positionBy(_arg_1.r);
            sMode = "grey";
            if (("fData" in _arg_1))
            {
                fData = _arg_1.fData;
            };
            if (("buttonNewEventType" in _arg_1))
            {
                this.eventType = _arg_1.buttonNewEventType;
            };
            if (("sMode" in _arg_1))
            {
                sMode = _arg_1.sMode.toLowerCase();
            };
            if (("eventTypes" in _arg_1))
            {
                eventTypes = _arg_1.eventTypes;
            };
            this.fDraw();
            getLayout().registerForEvents(this, eventTypes);
        }

        override public function fClose():void
        {
            removeEventListener(MouseEvent.CLICK, this.onBtnClick);
            getLayout().unregisterFrame(this);
            if (parent != null)
            {
                parent.removeChild(this);
            };
        }

        protected function fDraw():void
        {
            mouseEnabled = (mouseChildren = (!(sMode == "label")));
            if (((!(fData == null)) && (!(fData.sText == ""))))
            {
                if (sMode == "red")
                {
                    this.t1.text = "";
                    this.t2.text = fData.sText;
                    this.btn1.visible = false;
                    this.btn2.visible = true;
                }
                else
                {
                    this.t1.text = fData.sText;
                    this.t2.text = "";
                    this.btn1.visible = true;
                    this.btn2.visible = false;
                };
                visible = true;
            }
            else
            {
                this.t1.text = "";
                this.t2.text = "";
                this.btn1.visible = false;
                this.btn2.visible = false;
                visible = false;
            };
        }

        override public function notify(_arg_1:Object):void
        {
            if (("fData" in _arg_1))
            {
                fData = _arg_1.fData;
            };
            if (("buttonNewEventType" in _arg_1))
            {
                this.eventType = _arg_1.buttonNewEventType;
            };
            if (("sMode" in _arg_1))
            {
                sMode = _arg_1.sMode.toLowerCase();
            };
            if (("r" in _arg_1))
            {
                positionBy(_arg_1.r);
            };
            this.fDraw();
        }

        private function onBtnClick(_arg_1:MouseEvent):void
        {
            if (this.eventType != "none")
            {
                this.rootClass.mixer.playSound("Click");
                if (("sModeBroadcast" in fData))
                {
                    update({
                        "eventType":this.eventType,
                        "sModeBroadcast":fData.sModeBroadcast
                    });
                }
                else
                {
                    update({"eventType":this.eventType});
                };
            };
        }


    }
}//package 

