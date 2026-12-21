// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//ConnDetailMC

package 
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.text.TextField;
    import flash.utils.Timer;
    import flash.events.MouseEvent;
    import flash.events.TimerEvent;
    import flash.events.Event;
    import flash.events.*;
    import flash.net.*;
    import flash.utils.*;

    public class ConnDetailMC extends MovieClip 
    {

        public var btnBack:SimpleButton;
        public var btnContact:SimpleButton;
        public var mcPct:TextField;
        public var mcSpinner:MovieClip;
        public var mcSpinner2:MovieClip;
        public var txtBack:TextField;
        public var txtContact:TextField;
        public var txtDetail:TextField;
        private var timerConnDetail:Timer = new Timer(10000, 1);
        public var rootClass:MovieClip;
        private var minutes:int;
        private var countDownTimer:Timer;
        private var firstJoin:Boolean = false;

        public function ConnDetailMC(_arg_1:MovieClip)
        {
            this.rootClass = _arg_1;
            this.txtBack.mouseEnabled = false;
            this.mcPct.visible = false;
            this.txtDetail.mouseEnabled = false;
            this.txtContact.mouseEnabled = false;
            this.setBtnContact(false);
            this.btnBack.addEventListener(MouseEvent.CLICK, this.onBackClick, false, 0, true);
            this.timerConnDetail.removeEventListener(TimerEvent.TIMER, this.showBackButton);
            this.timerConnDetail.addEventListener(TimerEvent.TIMER, this.showBackButton, false, 0, true);
            this.btnContact.addEventListener(MouseEvent.CLICK, this.onContactClick, false, 0, true);
        }

        internal function setBtnContact(_arg_1:Boolean):void
        {
            this.txtContact.visible = _arg_1;
            this.btnContact.visible = _arg_1;
            if (_arg_1)
            {
                this.btnBack.x = 397.25;
                this.txtBack.x = 340.9;
                this.txtDetail.y = 397.3;
            }
            else
            {
                this.btnBack.x = 476.7;
                this.txtBack.x = 420.35;
                this.txtDetail.y = 364.7;
            };
        }

        internal function logout():void
        {
            trace(("[Game] ConnDetail logout at: " + this.rootClass.currentLabel));
            if (this.rootClass.sfc.isConnected)
            {
                this.rootClass.sfc.disconnect();
            };
            if (((this.rootClass.currentLabel == "Login") && (!(this.rootClass.mcLogin == null))))
            {
                this.rootClass.mcLogin.gotoAndStop("Init");
            }
            else
            {
                this.rootClass.gotoAndPlay("Login");
            };
        }

        internal function onContactClick(_arg_1:MouseEvent):void
        {
            this.logout();
            navigateToURL(new URLRequest("https://www.aq.com/help/aw-accounts-locked.asp"), "_blank");
            this.hideConn();
            FacebookConnect.StopPoll();
        }

        internal function onBackClick(_arg_1:MouseEvent=null):void
        {
            if (((((this.rootClass.currentLabel == "Game") && (this.rootClass.sfc.isConnected)) && (this.rootClass.litePreference.data.bDebugger)) && (!(this.rootClass.world == null))))
            {
                this.hideConn();
                return;
            };
            this.logout();
            this.hideConn();
            FacebookConnect.StopPoll();
        }

        public function showConn(_arg_1:String, _arg_2:Boolean=false, _arg_3:Boolean=false):void
        {
            this.setBtnContact(false);
            this.mcSpinner.visible = true;
            this.mcSpinner2.visible = true;
            this.btnBack.visible = false;
            this.txtBack.visible = false;
            this.txtBack.text = "Cancel";
            this.txtDetail.text = _arg_1;
            this.firstJoin = _arg_2;
            if (stage == null)
            {
                this.rootClass.addChild(this);
            };
            this.rootClass.setChildIndex(this, (this.rootClass.numChildren - 1));
            if (((!(this.timerConnDetail.running)) && (!(_arg_3))))
            {
                this.timerConnDetail.reset();
                this.timerConnDetail.start();
            };
        }

        public function showDisconnect(_arg_1:String):void
        {
            this.setBtnContact(false);
            this.btnBack.visible = true;
            this.txtBack.visible = true;
            this.txtBack.text = "Back";
            this.txtDetail.text = _arg_1;
            this.mcSpinner.visible = false;
            this.mcSpinner2.visible = false;
            this.mcPct.visible = false;
            if (stage == null)
            {
                this.rootClass.addChild(this);
            };
            if (this.timerConnDetail.running)
            {
                this.timerConnDetail.stop();
            };
        }

        public function showBackButton(_arg_1:TimerEvent=null):void
        {
            this.btnBack.visible = true;
            this.txtBack.visible = true;
        }

        public function showError(_arg_1:String):void
        {
            if (stage == null)
            {
                this.rootClass.addChild(this);
            };
            this.setBtnContact(true);
            this.txtDetail.htmlText = _arg_1;
            this.mcSpinner.visible = false;
            this.mcSpinner2.visible = false;
            this.txtBack.text = "Back";
            this.showBackButton();
        }

        public function hideConn():void
        {
            this.setBtnContact(false);
            if (stage != null)
            {
                this.rootClass.removeChild(this);
            };
        }

        public function showCountDown(_arg_1:int):void
        {
            this.countDownTimer = new Timer(60000, 1);
            this.minutes = _arg_1;
            this.addEventListener(Event.REMOVED_FROM_STAGE, this.onRemove, false, 0, true);
            this.countDownTimer.addEventListener(TimerEvent.TIMER, this.onCountdown, false, 0, true);
            this.countDownTimer.start();
        }

        private function onRemove(_arg_1:Event):void
        {
            this.countDownTimer.removeEventListener(TimerEvent.TIMER, this.onCountdown);
        }

        private function onCountdown(_arg_1:TimerEvent):void
        {
            this.minutes--;
            this.countDownTimer.stop();
            if (this.minutes > 0)
            {
                this.countDownTimer.reset();
                this.countDownTimer.start();
            }
            else
            {
                this.countDownTimer.removeEventListener(TimerEvent.TIMER, this.onCountdown);
            };
        }


    }
}//package 

