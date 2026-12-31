// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.mcForgotPassword_73

package spider_fla
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.text.TextField;
    import flash.utils.Dictionary;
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

    public dynamic class mcForgotPassword_73 extends MovieClip 
    {

        public var btnBack:SimpleButton;
        public var btnCancel:SimpleButton;
        public var btnContinue:SimpleButton;
        public var btnSubmit:SimpleButton;
        public var txtResponse:TextField;
        public var __setTabDict:Dictionary = new Dictionary(true);
        public var __lastFrameTab:int = -1;

        public function mcForgotPassword_73()
        {
            addFrameScript(0, this.frame1, 10, this.frame11);
            addEventListener(Event.FRAME_CONSTRUCTED, this.__setTab_handler, false, 0, true);
        }

        internal function __setTab_btnSubmit_mcForgotPassword_Layer3_0(_arg_1:int):*
        {
            if (((((!(this.btnSubmit == null)) && (_arg_1 >= 1)) && (_arg_1 <= 10)) && ((this.__setTabDict[this.btnSubmit] == undefined) || (!((int(this.__setTabDict[this.btnSubmit]) >= 1) && (int(this.__setTabDict[this.btnSubmit]) <= 10))))))
            {
                this.__setTabDict[this.btnSubmit] = _arg_1;
                this.btnSubmit.tabIndex = 3;
            };
        }

        internal function __setTab_btnCancel_mcForgotPassword_Layer3_0(_arg_1:int):*
        {
            if (((((!(this.btnCancel == null)) && (_arg_1 >= 1)) && (_arg_1 <= 10)) && ((this.__setTabDict[this.btnCancel] == undefined) || (!((int(this.__setTabDict[this.btnCancel]) >= 1) && (int(this.__setTabDict[this.btnCancel]) <= 10))))))
            {
                this.__setTabDict[this.btnCancel] = _arg_1;
                this.btnCancel.tabIndex = 3;
            };
        }

        internal function __setTab_btnContinue_mcForgotPassword_Layer3_10(_arg_1:int):*
        {
            if (((((!(this.btnContinue == null)) && (_arg_1 >= 11)) && (_arg_1 <= 22)) && ((this.__setTabDict[this.btnContinue] == undefined) || (!((int(this.__setTabDict[this.btnContinue]) >= 11) && (int(this.__setTabDict[this.btnContinue]) <= 22))))))
            {
                this.__setTabDict[this.btnContinue] = _arg_1;
                this.btnContinue.tabIndex = 3;
            };
        }

        internal function __setTab_btnBack_mcForgotPassword_Layer3_10(_arg_1:int):*
        {
            if (((((!(this.btnBack == null)) && (_arg_1 >= 11)) && (_arg_1 <= 22)) && ((this.__setTabDict[this.btnBack] == undefined) || (!((int(this.__setTabDict[this.btnBack]) >= 11) && (int(this.__setTabDict[this.btnBack]) <= 22))))))
            {
                this.__setTabDict[this.btnBack] = _arg_1;
                this.btnBack.tabIndex = 3;
            };
        }

        internal function __setTab_handler(_arg_1:Object):*
        {
            var _local_2:int = currentFrame;
            if (this.__lastFrameTab == _local_2)
            {
                return;
            };
            this.__lastFrameTab = _local_2;
            this.__setTab_btnSubmit_mcForgotPassword_Layer3_0(_local_2);
            this.__setTab_btnCancel_mcForgotPassword_Layer3_0(_local_2);
            this.__setTab_btnContinue_mcForgotPassword_Layer3_10(_local_2);
            this.__setTab_btnBack_mcForgotPassword_Layer3_10(_local_2);
        }

        internal function frame1():*
        {
            stop();
        }

        internal function frame11():*
        {
            stop();
        }


    }
}//package spider_fla

