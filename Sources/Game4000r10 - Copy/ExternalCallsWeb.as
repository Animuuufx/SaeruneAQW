// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//ExternalCallsWeb

package 
{
    import __AS3__.vec.Vector;
    import flash.display.MovieClip;
    import flash.external.*;

    public class ExternalCallsWeb 
    {

        private static const ALLOWED_JS_FUNCTIONS:Vector.<String> = new <String>["showIt", "setToken", "setUpPayment", "getGroup", "fbLogin", "fbLogout", "fbLoginWithPermissions", "fbLoginNoAuth", "showFeedDialog", "GetCurrentUser", "setGameObject", "openAdsWindow", "closeAdsWindow"];

        private var sourceID:String;
        private var isFBSource:Boolean = false;
        private var rootClass:MovieClip;
        private var conn:*;

        public function ExternalCallsWeb(_arg_1:String, _arg_2:MovieClip)
        {
            this.sourceID = _arg_1;
            this.isFBSource = (this.sourceID == "FACEBOOK");
            this.rootClass = _arg_2;
            this.conn = ExternalInterface.addCallback("SendMessage", this.rootClass.FBMessage);
        }

        public function setGameObject(_arg_1:Object):void
        {
            ExternalInterface.call("setGameObject", _arg_1);
        }

        public function showFeedDialog(_arg_1:String, _arg_2:String, _arg_3:String):void
        {
            if (!this.isFBSource)
            {
                return;
            };
            ExternalInterface.call("showFeedDialog", _arg_1, _arg_2, _arg_3);
        }

        public function fbLogin():void
        {
            ExternalInterface.call("fbLoginNoAuth", "email,publish_actions", "fbLogin");
        }

        public function fbLoginWithPermissions():void
        {
            ExternalInterface.call("fbLoginWithPermissions", "email,publish_actions", "linkAccount");
        }

        public function fbLogout():void
        {
            ExternalInterface.call("fbLogout", "Logout");
        }

        public function getFBUser():void
        {
            if (!this.rootClass.params.FBID)
            {
                return;
            };
            ExternalInterface.call("GetCurrentUser");
        }

        public function showIt(_arg_1:String):void
        {
            var _local_2:* = "none";
            ExternalInterface.call("showIt", _arg_1, this.rootClass.world.myAvatar.objData.iAge, this.rootClass.world.myAvatar.objData.UserID, _local_2, this.rootClass.world.myAvatar.isUpgraded());
        }

        public function callJSFunction(_arg_1:String):void
        {
            if (ALLOWED_JS_FUNCTIONS.indexOf(_arg_1) == -1)
            {
                trace(("Security: Blocked non-whitelisted JS function call: " + _arg_1));
                return;
            };
            ExternalInterface.call(_arg_1);
        }

        public function getQueryString():String
        {
            return (ExternalInterface.call("window.location.search.substring", 1));
        }

        public function setToken(_arg_1:Object):void
        {
            ExternalInterface.call("setToken", _arg_1.strToken);
        }

        public function setUpPayment(_arg_1:String):void
        {
            ExternalInterface.call("setUpPayment", this.rootClass.world.myAvatar.objData.CharID, _arg_1, "");
        }

        public function logQuestProgress(_arg_1:int, _arg_2:String):void
        {
            // Saerune keeps quest progress on its own game server.
            // Do not forward legacy AQWorlds tracking to the hosting page.
        }

        public function getGroup():int
        {
            return (ExternalInterface.call("getGroup"));
        }


    }
}//package 

