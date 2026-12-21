// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//ExternalCalls

package 
{
    import flash.display.MovieClip;
    import flash.net.URLRequest;
    import flash.net.URLLoader;
    import flash.events.IOErrorEvent;
    import flash.events.SecurityErrorEvent;
    import flash.events.*;
    import flash.net.*;

    public class ExternalCalls 
    {

        private var isWeb:Boolean = false;
        private var sourceID:String;
        private var isFBSource:Boolean = false;
        private var rootClass:MovieClip;
        private var conn:*;
        private var webCall:ExternalCallsWeb;

        public function ExternalCalls(_arg_1:Boolean, _arg_2:String, _arg_3:MovieClip)
        {
            this.isWeb = Game.ISWEB;
            this.sourceID = _arg_2;
            this.isFBSource = (this.sourceID == "FACEBOOK");
            this.rootClass = _arg_3;
            if (this.isWeb)
            {
                this.webCall = new ExternalCallsWeb(_arg_2, _arg_3);
            };
        }

        public function setGameObject(_arg_1:Object):void
        {
            if (this.isWeb)
            {
                this.webCall.setGameObject(_arg_1);
            };
        }

        public function showFeedDialog(_arg_1:String, _arg_2:String, _arg_3:String):void
        {
            if (!this.isFBSource)
            {
                return;
            };
            if (this.isWeb)
            {
                this.webCall.showFeedDialog(_arg_1, _arg_2, _arg_3);
            };
        }

        public function fbLogin():void
        {
            if (this.isWeb)
            {
                this.webCall.fbLogin();
            };
        }

        public function fbLoginWithPermissions():void
        {
            if (this.isWeb)
            {
                this.webCall.fbLoginWithPermissions();
            };
        }

        public function fbLogout():void
        {
            if (this.isWeb)
            {
                this.webCall.fbLogout();
            };
        }

        public function getFBUser():void
        {
            if (this.isWeb)
            {
                this.webCall.getFBUser();
            };
        }

        public function showIt(_arg_1:String):void
        {
            var _local_3:String;
            var _local_4:URLRequest;
            var _local_5:URLLoader;
            var _local_2:Boolean = this.isWeb;
            switch (_arg_1)
            {
                case "level10":
                    navigateToURL(new URLRequest("https://www.aq.com/aw-level10.asp"), "_blank");
                    _local_2 = false;
                    break;
                case "signup":
                    _local_3 = encodeURIComponent(String(this.rootClass.world.myAvatar.objData.UserID));
                    navigateToURL(new URLRequest(("https://www.aq.com/aw-welcome.asp?id=" + _local_3)), "_blank");
                    _local_4 = new URLRequest((("https://www.aq.com/game/quest.asp?userid=" + _local_3) + "&qvalue=1"));
                    _local_4.method = URLRequestMethod.GET;
                    _local_5 = new URLLoader();
                    _local_5.addEventListener(IOErrorEvent.IO_ERROR, this.onQuestTrackError, false, 0, true);
                    _local_5.addEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onQuestTrackSecurityError, false, 0, true);
                    _local_5.load(_local_4);
                    break;
                case "login":
                    break;
                default:
                    if (!this.isWeb)
                    {
                        navigateToURL(new URLRequest("https://www.aq.com/aextras/offers/"), "_blank");
                    };
            };
            if (this.webCall)
            {
                this.webCall.showIt(_arg_1);
            };
        }

        public function callJSFunction(_arg_1:String):void
        {
            if (this.isWeb)
            {
                this.webCall.callJSFunction(_arg_1);
            };
        }

        public function getQueryString():String
        {
            if (this.isWeb)
            {
                return (this.webCall.getQueryString());
            };
            return ("");
        }

        public function setToken(_arg_1:Object):void
        {
            if (this.isWeb)
            {
                this.webCall.setToken(_arg_1);
            };
        }

        public function setUpPayment(_arg_1:String):void
        {
            if (this.isWeb)
            {
                this.webCall.setUpPayment(_arg_1);
            }
            else
            {
                navigateToURL(new URLRequest("https://www.aq.com/order-now/direct/"), "_blank");
            };
        }

        public function logQuestProgress(uid:int, qsVal:String):void
        {
            var userIdEnc:String;
            var qsValEnc:String;
            var request:URLRequest;
            var loader:URLLoader;
            try
            {
                userIdEnc = encodeURIComponent(String(this.rootClass.world.myAvatar.objData.UserID));
                qsValEnc = encodeURIComponent(qsVal);
                request = new URLRequest(((("https://www.aq.com/game/quest.asp?userid=" + userIdEnc) + "&qvalue=") + qsValEnc));
                request.method = URLRequestMethod.GET;
                loader = new URLLoader();
                loader.addEventListener(IOErrorEvent.IO_ERROR, this.onQuestTrackError, false, 0, true);
                loader.addEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onQuestTrackSecurityError, false, 0, true);
                loader.load(request);
            }
            catch(e:Error)
            {
                trace(("[Game] ERR quest tracking request: " + e.message));
            };
        }

        private function onQuestTrackError(_arg_1:IOErrorEvent):void
        {
            trace(("[Game] ERR quest tracking IO: " + _arg_1.text));
        }

        private function onQuestTrackSecurityError(_arg_1:SecurityErrorEvent):void
        {
            trace(("[Game] ERR quest tracking security: " + _arg_1.text));
        }

        public function getGroup():int
        {
            if (this.isWeb)
            {
                return (this.webCall.getGroup());
            };
            return (1);
        }


    }
}//package 

