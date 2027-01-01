// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//FBListener

package 
{
    import flash.display.MovieClip;
    import flash.display.Bitmap;
    import flash.display.Loader;
    import flash.net.URLRequest;
    import flash.net.URLVariables;
    import flash.events.Event;
    import flash.events.IOErrorEvent;
    import flash.display.*;
    import flash.events.*;
    import flash.system.*;
    import flash.net.*;
    import flash.external.*;

    public class FBListener 
    {

        private var rootClass:MovieClip;
        private var fbID:Number = 0;
        private var strToken:String;
        private var fbName:String;
        private var fbEmail:String;
        private var fbIP:String;
        private var imgURL:String;
        private var fbImg:Bitmap;
        private var fbDOB:String;
        private var imgLoader:Loader = new Loader();
        private var imgLoaded:Boolean = false;

        public function FBListener(_arg_1:MovieClip)
        {
            this.rootClass = _arg_1;
            Security.allowDomain("fbcdn-profile-a.akamaihd.net");
            Security.loadPolicyFile("https://fbcdn-profile-a.akamaihd.net/crossdomain.xml");
        }

        public function consoleLog(_arg_1:String):void
        {
            trace(_arg_1);
        }

        public function handleFBEvent(cmd:String, fbData:*):*
        {
            var tokens:Array;
            var rand:Number;
            var url:String;
            var request:URLRequest;
            var variables:URLVariables;
            this.consoleLog(("fb callback received, cmd: " + cmd));
            switch (cmd)
            {
                case "linkAccount":
                    if (this.rootClass.params.FBID)
                    {
                        ExternalInterface.call("GetCurrentUser");
                    };
                    return;
                case "GetCurrentUserComplete":
                    this.consoleLog(("FBData::::::::>>>>> " + fbData));
                    tokens = fbData.split(",");
                    this.fbID = Number(tokens[0]);
                    this.fbName = tokens[1];
                    this.fbEmail = tokens[2];
                    this.strToken = tokens[4];
                    this.fbIP = tokens[5];
                    this.consoleLog(((((((((("HANDLE FB EVENT USER DATA:   fbID: " + this.fbID) + " strToken: ") + this.strToken) + " fbName: ") + this.fbName) + " fbEMail: ") + this.fbEmail) + " fbIP: ") + this.fbIP));
                    try
                    {
                        if ((((this.fbID > 0) && (!(this.rootClass.sfc == null))) && (!(this.strToken == null))))
                        {
                            this.consoleLog("!!   fb sfc sendxt   !!");
                            this.rootClass.sfc.sendXtMessage("zm", "fbCmd", ["linkAccount", this.fbID, this.fbName, this.fbEmail, this.fbIP], "str", 1);
                        };
                        if (this.rootClass.mcO != null)
                        {
                            this.rootClass.mcO.checkFBStatus();
                        };
                    }
                    catch(e:Error)
                    {
                        consoleLog("Something null happened");
                    };
                    FacebookConnect.Me = new Object();
                    FacebookConnect.Me.id = this.fbID;
                    FacebookConnect.Me.name = this.fbName;
                    FacebookConnect.Me.email = this.fbEmail;
                    try
                    {
                        FacebookConnect.Me.birthday = tokens[3];
                    }
                    catch(e:Error)
                    {
                        FacebookConnect.Me.birthday = "5/5/2001";
                        consoleLog("Facebook Birthday is undefined");
                    };
                    if (this.fbID)
                    {
                        FacebookConnect.isLoggedIn = true;
                        if (this.rootClass.FBConnectCallback != null)
                        {
                            this.consoleLog("======> FBConnectCallback <======");
                            this.rootClass.FBConnectCallback();
                            this.rootClass.FBConnectCallback = null;
                        };
                    };
                    return;
                case "GetCurrentUserLogin":
                    tokens = fbData.split(",");
                    this.fbID = Number(tokens[0]);
                    this.fbName = tokens[1];
                    this.fbEmail = tokens[2];
                    this.fbDOB = tokens[3];
                    this.strToken = tokens[4];
                    this.fbIP = tokens[5];
                    this.imgURL = tokens[6];
                    FacebookConnect.isLoggedIn = true;
                    FacebookConnect.Me = new Object();
                    FacebookConnect.Me.id = this.fbID;
                    FacebookConnect.Me.name = this.fbName;
                    FacebookConnect.Me.email = this.fbEmail;
                    try
                    {
                        FacebookConnect.Me.birthday = tokens[3];
                    }
                    catch(e:Error)
                    {
                        FacebookConnect.Me.birthday = "5/5/2001";
                        consoleLog("Facebook Birthday is undefined");
                    };
                    if (this.rootClass.FBConnectCallback != null)
                    {
                        this.consoleLog("======> FBConnectCallback <======");
                        this.rootClass.FBConnectCallback();
                        this.rootClass.FBConnectCallback = null;
                    };
                    return;
                case "fbLogin":
                    if (fbData.indexOf("status:undefined") > -1)
                    {
                        return;
                    };
                    tokens = fbData.split(";");
                    this.fbID = Number(tokens[1].split(":")[1]);
                    this.strToken = String(tokens[2].split(":")[1]);
                    this.consoleLog(("fbLogin received = fbData = " + fbData));
                    if (this.fbID < 1) break;
                    ExternalInterface.call("GetCurrentUserLogin");
                    this.rootClass.mcConnDetail.showConn("Authenticating Account Info...");
                    rand = this.rootClass.rand();
                    url = ("cf-userlogin.asp?ran=" + rand);
                    if ((((String(this.rootClass.loaderInfo.url).toLowerCase().indexOf("file://") >= 0) || (String(this.rootClass.loaderInfo.url).toLowerCase().indexOf("cdn.aq.com") >= 0)) || (String(this.rootClass.loaderInfo.url).toLowerCase().indexOf("aqworldscdn.aq.com") >= 0)))
                    {
                        url = ("https://www.aq.com/game/" + url);
                    }
                    else
                    {
                        url = ((this.rootClass.params.loginURL + "?ran=") + rand);
                    };
                    request = new URLRequest(url);
                    variables = new URLVariables();
                    variables.fbid = this.fbID;
                    variables.fbtoken = this.strToken;
                    request.data = variables;
                    request.method = URLRequestMethod.POST;
                    FacebookConnect.isLoggedIn = true;
                    FacebookConnect.AccessToken = this.strToken;
                    FacebookConnect.SaveToken();
                    this.rootClass.loginLoader.removeEventListener(Event.COMPLETE, this.rootClass.onLoginComplete);
                    this.rootClass.loginLoader.addEventListener(Event.COMPLETE, this.rootClass.onLoginComplete);
                    this.rootClass.loginLoader.addEventListener(IOErrorEvent.IO_ERROR, this.rootClass.onLoginError, false, 0, true);
                    try
                    {
                        this.rootClass.loginLoader.load(request);
                    }
                    catch(error:Error)
                    {
                        consoleLog("Unable to load URL");
                    };
                    return;
                case "Logout":
                    this.fbID = 0;
                    this.strToken = "";
                    FacebookConnect.ClearToken();
                    if (this.rootClass.mcO != null)
                    {
                        this.rootClass.mcO.checkFBStatus();
                    };
                    return;
            };
        }

        private function imgComplete(_arg_1:Event):void
        {
            this.fbImg = Bitmap(_arg_1.target.content);
            this.fbImg.width = 62;
            this.fbImg.height = 60;
            this.imgLoaded = true;
        }

        private function imgError(_arg_1:IOErrorEvent):void
        {
            trace(("[Game] ERR FBListener image load: " + _arg_1.text));
            this.imgLoaded = false;
        }

        public function handleEvent(_arg_1:Array):void
        {
            switch (_arg_1[2])
            {
                case "Link":
                    if (_arg_1[3] == "false")
                    {
                        ExternalInterface.call("fbLogout", "Logout");
                    };
                    return;
                case "unlink":
                    if (_arg_1[3] == "true")
                    {
                        ExternalInterface.call("fbLogout", "Logout");
                        this.fbID = 0;
                    };
                    if (this.rootClass.mcO != null)
                    {
                        this.rootClass.mcO.checkFBStatus();
                        this.rootClass.mcO.closeUnlink();
                    };
                    return;
            };
        }

        public function doFBLogin(ID:Number, Token:String):*
        {
            this.fbID = ID;
            this.strToken = Token;
            if (this.fbID < 1)
            {
                return;
            };
            ExternalInterface.call("GetCurrentUserLogin");
            this.rootClass.mcConnDetail.showConn("Authenticating Account Info...");
            var rand:Number = this.rootClass.rand();
            var url:String = ("cf-userlogin.asp?ran=" + rand);
            if ((((String(this.rootClass.loaderInfo.url).toLowerCase().indexOf("file://") >= 0) || (String(this.rootClass.loaderInfo.url).toLowerCase().indexOf("cdn.aq.com") >= 0)) || (String(this.rootClass.loaderInfo.url).toLowerCase().indexOf("aqworldscdn.aq.com") >= 0)))
            {
                url = ("https://www.aq.com/game/" + url);
            }
            else
            {
                url = ((this.rootClass.params.loginURL + "?ran=") + rand);
            };
            var request:URLRequest = new URLRequest(url);
            var variables:URLVariables = new URLVariables();
            variables.fbid = this.fbID;
            variables.fbtoken = this.strToken;
            request.data = variables;
            request.method = URLRequestMethod.POST;
            this.rootClass.loginLoader.removeEventListener(Event.COMPLETE, this.rootClass.onLoginComplete);
            this.rootClass.loginLoader.addEventListener(Event.COMPLETE, this.rootClass.onLoginComplete);
            this.rootClass.loginLoader.addEventListener(IOErrorEvent.IO_ERROR, this.rootClass.onLoginError, false, 0, true);
            try
            {
                this.rootClass.loginLoader.load(request);
            }
            catch(error:Error)
            {
                consoleLog("Unable to load URL");
            };
        }

        public function fbLogout():void
        {
            this.fbID = 0;
            this.strToken = "";
        }

        public function logoutFromFB():void
        {
            ExternalInterface.call("fbLogout", "Logout");
        }

        public function get isLoggedIn():Boolean
        {
            return (this.fbID > 0);
        }

        public function get ID():Number
        {
            return (this.fbID);
        }

        public function get Token():String
        {
            return (this.strToken);
        }

        public function get Loaded():Boolean
        {
            return (this.imgLoaded);
        }

        public function get FBImage():Bitmap
        {
            return (this.fbImg);
        }

        public function get Name():String
        {
            return (this.fbName);
        }


    }
}//package 

