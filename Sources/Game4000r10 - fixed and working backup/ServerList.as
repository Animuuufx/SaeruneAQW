// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//ServerList

package 
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.geom.ColorTransform;
    import flash.utils.Timer;
    import flash.display.DisplayObject;
    import flash.events.TimerEvent;
    import flash.net.URLVariables;
    import flash.net.URLLoader;
    import flash.net.URLRequest;
    import flash.events.MouseEvent;
    import flash.events.Event;
    import flash.events.IOErrorEvent;
    import flash.events.SecurityErrorEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.net.*;
    import flash.utils.*;

    public class ServerList extends MovieClip 
    {

        public var bg:MovieClip;
        public var iList:MovieClip;
        public var l1:MovieClip;
        public var l2:MovieClip;
        public var legend:MovieClip;
        public var liveLink:MovieClip;
        public var txtServerSelect:TextField;
        public var uCount:MovieClip;
        private var objLogin:Object;
        private var rootClass:MovieClip;
        private var arrServers:Array;
        private var blackCT:ColorTransform = new ColorTransform();
        private var iCap:int = 0;
        private var mDown:Boolean = false;
        private var hRun:int = 0;
        private var dRun:int = 0;
        private var mbY:int = 0;
        private var mhY:int = 0;
        private var mbD:int = 0;
        private var ox:int = 0;
        private var oy:int = 0;
        private var mox:int = 0;
        private var moy:int = 0;
        private var scrTgt:MovieClip;
        private var whiteListA:Array = ["74.53.22.26", "74.53.7.201"];
        private var whiteListB:Array = ["74.53.7.201"];
        private var langMap:Object = {
            "xx":"Canned-Chat",
            "en":"English",
            "pt":"Portuguese",
            "ph":"Philippines",
            "it":"Global"
        };
        private var iTotal:int = 0;
        internal var tRefresh:Timer = new Timer(1000, 5);

        public function ServerList()
        {
            var itemClass:Class;
            var server:MovieClip;
            var n:int;
            var lch:DisplayObject;
            super();
            addFrameScript(0, this.frame1, 1, this.frame2);
            visible = false;
            this.objLogin = Game.objLogin;
            this.rootClass = MovieClip(root);
            this.legend.fbWindow.btnFBID.visible = false;
            if (FacebookConnect.isLoggedIn)
            {
                this.legend.fbNoLink.visible = false;
                this.legend.fbWindow.visible = true;
                this.legend.fbWindow.fbImg.visible = true;
                this.legend.fbWindow.btnFBLogout.visible = true;
                try
                {
                    this.legend.fbWindow.txtFBName.text = FacebookConnect.Me.name;
                }
                catch(e)
                {
                    trace(("[Game] ERR ServerList fbName: " + e));
                };
            }
            else
            {
                this.legend.fbWindow.visible = false;
                this.legend.fbNoLink.visible = true;
                this.legend.fbWindow.addEventListener(MouseEvent.CLICK, this.onBackClick, false, 0, true);
            };
            this.txtServerSelect.text = (Game.loginInfo.strUsername + ", please select a server.");
            if (this.objLogin.iAccess >= 70)
            {
                this.arrServers = this.whiteList(this.objLogin.servers, []);
            }
            else
            {
                if (Game.bPTR)
                {
                    if (this.objLogin.iAccess >= 40)
                    {
                        this.arrServers = this.whiteList(this.objLogin.servers, this.whiteListA);
                    }
                    else
                    {
                        this.arrServers = this.whiteList(this.objLogin.servers, this.whiteListB);
                    };
                    this.liveLink.alpha = 100;
                }
                else
                {
                    this.arrServers = this.whiteList(this.objLogin.servers, []);
                };
            };
            this.rootClass.serialCmd.servers = this.objLogin.servers;
            this.blackCT.color = 0;
            var drawnItems:int;
            var i:* = 0;
            while (i < this.arrServers.length)
            {
                itemClass = (this.iList.iProto.constructor as Class);
                server = (this.iList.addChildAt(new (itemClass)(), 0) as MovieClip);
                if (this.objLogin.iLevel >= this.arrServers[i].iLevel)
                {
                    server.ttStr = "";
                    if ((drawnItems % 2) > 0)
                    {
                        server.x = 286;
                    }
                    else
                    {
                        server.x = 0;
                    };
                    server.y = (Math.floor((drawnItems / 2)) * 32);
                    server.obj = this.arrServers[i];
                    server.tName.ti.text = this.arrServers[i].sName;
                    try
                    {
                        server.mcPop.txtLang.text = this.langMap[this.arrServers[i].sLang];
                    }
                    catch(e)
                    {
                        server.mcPop.txtLang.text = "English";
                    };
                    if (this.arrServers[i].bUpg == 1)
                    {
                        server.mcPop.txtLang.text = "Member";
                    };
                    this.iTotal = (this.iTotal + int(this.arrServers[i].iCount));
                    if (this.objLogin.iAccess >= 40)
                    {
                        this.iCap = (parseInt(this.arrServers[i].iMax) + 10000);
                    }
                    else
                    {
                        if (this.objLogin.iUpgDays >= 0)
                        {
                            this.iCap = (parseInt(this.arrServers[i].iMax) + 1000);
                        }
                        else
                        {
                            this.iCap = parseInt(this.arrServers[i].iMax);
                        };
                    };
                    this.arrServers[i].iMax = this.iCap;
                    server.iconStandard.visible = false;
                    server.iconSafe.visible = false;
                    server.iconLegen.visible = false;
                    server.iconChat.visible = true;
                    server.iconChat.nullset.visible = false;
                    server.iconTest.visible = false;
                    if (this.arrServers[i].bUpg == 0)
                    {
                        server.ttStr = (server.ttStr + "This is a free server. ");
                    }
                    else
                    {
                        server.ttStr = (server.ttStr + "This is an upgrade-only server. ");
                        server.tName.ti.textColor = 16763955;
                    };
                    if (this.arrServers[i].iChat == 0)
                    {
                        server.iconSafe.visible = true;
                        server.iconChat.nullset.visible = true;
                        server.ttStr = (server.ttStr + "Only Canned Chat enabled.");
                    }
                    else
                    {
                        if (this.arrServers[i].iChat == 1)
                        {
                            server.iconChat.alpha = 0.5;
                            server.ttStr = (server.ttStr + "Chat is limited.");
                        }
                        else
                        {
                            server.ttStr = (server.ttStr + "Chat is enabled.");
                        };
                        if (this.arrServers[i].bUpg == 1)
                        {
                            server.iconLegen.visible = true;
                        }
                        else
                        {
                            server.iconStandard.visible = true;
                        };
                        server.iconChat.visible = true;
                    };
                    if (this.arrServers[i].sName == "Class Test Realm")
                    {
                        server.iconStandard.visible = false;
                        server.iconTest.visible = true;
                    };
                    n = this.arrServers[i].iCount;
                    server.mcPop.visible = true;
                    server.iconFull.visible = false;
                    if (n < this.iCap)
                    {
                        server.mcPop.txtPopulation.text = n;
                    }
                    else
                    {
                        server.mcPop.visible = false;
                        server.iconFull.visible = true;
                        server.ttStr = "Server is full.";
                    };
                    if (this.arrServers[i].bOnline == 1)
                    {
                        if (this.langMap[this.rootClass.params.sLang] == null)
                        {
                            this.rootClass.params.sLang = "en";
                        };
                        server.bgOn.gotoAndStop("Online");
                        server.mcNonPreferred.visible = false;
                        server.iconOffline.visible = false;
                    }
                    else
                    {
                        server.bgOn.gotoAndStop("Offline");
                        server.iconOffline.visible = true;
                        server.iconStandard.visible = false;
                        server.iconSafe.visible = false;
                        server.iconLegen.visible = false;
                        server.iconChat.visible = false;
                        server.iconTest.visible = false;
                        server.mcPop.visible = false;
                        server.tName.alpha = 0.8;
                        server.ttStr = "Server is temporarily offline.";
                    };
                    server.mouseChildren = false;
                    server.addEventListener(MouseEvent.CLICK, this.onServerClick, false, 0, true);
                    server.addEventListener(MouseEvent.MOUSE_OVER, this.onMouseOver, false, 0, true);
                    server.addEventListener(MouseEvent.MOUSE_OUT, this.onMouseOut, false, 0, true);
                    if ((((((this.arrServers[i].bOnline == 0) || (n >= this.iCap)) || ((this.arrServers[i].bUpg == 1) && (this.objLogin.iUpgDays < 0))) || (((this.arrServers[i].iChat > 0) && (this.objLogin.iAge < 13)) && (this.objLogin.iUpgDays < 0))) || ((this.arrServers[i].iChat > 0) && (this.objLogin.bCCOnly == 1))))
                    {
                        server.buttonMode = true;
                    }
                    else
                    {
                        server.mouseChildren = false;
                        server.buttonMode = true;
                    };
                    drawnItems = (drawnItems + 1);
                };
                i++;
            };
            this.iList.iProto.visible = false;
            this.l2.y = ((this.iList.y + this.iList.height) + 10);
            this.legend.y = (this.l2.y + 8);
            var bgh:int = int(this.bg.height);
            this.bg.height = int(((this.legend.y + this.legend.height) + 7));
            this.bg.y = (this.bg.y + int(((this.bg.height - bgh) / 2)));
            var ts:String = "";
            if (this.iTotal > 0)
            {
                this.uCount.ti.htmlText = '<font color="#FFBB3E">';
                this.uCount.ti.htmlText = (this.uCount.ti.htmlText + this.rootClass.strNumWithCommas(this.iTotal));
                this.uCount.ti.htmlText = (this.uCount.ti.htmlText + "</font>");
                this.uCount.t2.x = (this.uCount.ti.textWidth + 7);
            }
            else
            {
                this.uCount.visible = false;
            };
            MovieClip(this).y = int((275 - (MovieClip(this).height / 2)));
            this.legend.btnRefresh.addEventListener(MouseEvent.CLICK, this.onRefreshClick, false, 0, true);
            this.legend.txtRefresh.mouseEnabled = false;
            this.tRefresh.addEventListener(TimerEvent.TIMER, this.onRefreshCooldown, false, 0, true);
            this.tRefresh.start();
            this.legend.btnBack.addEventListener(MouseEvent.CLICK, this.onBackClick, false, 0, true);
            this.legend.btnHelp.addEventListener(MouseEvent.CLICK, this.onHelpClick, false, 0, true);
            this.legend.btnManage.addEventListener(MouseEvent.CLICK, this.onManageClick, false, 0, true);
            var legendKeep:Array = ["btnBack", "btnHelp", "btnManage", "btnRefresh", "fbWindow"];
            var li:int;
            while (li < this.legend.numChildren)
            {
                lch = this.legend.getChildAt(li);
                if (((lch is MovieClip) && (legendKeep.indexOf(lch.name) < 0)))
                {
                    MovieClip(lch).mouseEnabled = false;
                    MovieClip(lch).mouseChildren = false;
                };
                li = (li + 1);
            };
            this.legend.addEventListener(MouseEvent.CLICK, this.onLegendClick, false, 0, true);
            this.legend.fbWindow.btnFBLogout.addEventListener(MouseEvent.CLICK, this.onFBLogoutClick, false, 0, true);
            this.legend.fbWindow.btnFBLogout.buttonMode = true;
            if (FacebookConnect.isLoggedIn)
            {
                try
                {
                    if (this.rootClass.FBApi.FBImage != null)
                    {
                        this.legend.fbImg.removeChildAt(0);
                        this.legend.fbWindow.fbImg.addChildAt(this.rootClass.FBApi.FBImage, 1);
                    };
                }
                catch(e)
                {
                };
            };
        }

        private function onRefreshCooldown(_arg_1:TimerEvent):void
        {
            this.legend.txtRefresh.text = ((this.tRefresh.currentCount > 4) ? "Refresh" : (("Refresh (" + (5 - this.tRefresh.currentCount)) + ")"));
            if (this.tRefresh.currentCount > 4)
            {
                this.tRefresh.removeEventListener(TimerEvent.TIMER, this.onRefreshClick);
            };
        }

        private function onRefreshClick(_arg_1:MouseEvent):*
        {
            var _local_5:URLVariables;
            if (this.tRefresh.running)
            {
                return;
            };
            this.rootClass.mcLogin.gotoAndStop("Init");
            var _local_2:URLLoader = new URLLoader();
            var _local_3:String = (((Game.serverGamePath + ((Game.objLogin.iAccess >= 24) ? "api/data/serversext" : "api/data/servers")) + "?v=") + Math.random());
            var _local_4:URLRequest = new URLRequest(_local_3);
            _local_2.addEventListener(Event.COMPLETE, this.onServerListComplete, false, 0, true);
            _local_2.addEventListener(IOErrorEvent.IO_ERROR, this.onServerListError, false, 0, true);
            _local_2.addEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onServerListSecurityError, false, 0, true);
            if (Game.objLogin.iAccess >= 24)
            {
                _local_5 = new URLVariables();
                _local_5.uid = Game.objLogin.userid;
                _local_5.token = Game.objLogin.sToken;
                _local_4.data = _local_5;
                _local_4.method = URLRequestMethod.POST;
            }
            else
            {
                _local_4.method = URLRequestMethod.GET;
            };
            _local_2.load(_local_4);
        }

        private function cleanupServerListLoader(_arg_1:URLLoader):void
        {
            if (_arg_1 != null)
            {
                _arg_1.removeEventListener(Event.COMPLETE, this.onServerListComplete);
                _arg_1.removeEventListener(IOErrorEvent.IO_ERROR, this.onServerListError);
                _arg_1.removeEventListener(SecurityErrorEvent.SECURITY_ERROR, this.onServerListSecurityError);
            };
        }

        private function onServerListComplete(_arg_1:Event):void
        {
            this.cleanupServerListLoader((_arg_1.target as URLLoader));
            if (_arg_1.target.data.indexOf("{notused}") == -1)
            {
                trace("[Game] server list refreshed");
                Game.objLogin.servers = JSON.parse(_arg_1.target.data);
            }
            else
            {
                trace("[Game] ERR server list refresh failed");
            };
            this.rootClass.mcLogin.gotoAndStop("Servers");
        }

        private function onServerListError(_arg_1:IOErrorEvent):void
        {
            this.cleanupServerListLoader((_arg_1.target as URLLoader));
            trace(("[Game] ERR server list refresh IO: " + _arg_1.text));
            this.rootClass.mcLogin.gotoAndStop("Servers");
        }

        private function onServerListSecurityError(_arg_1:SecurityErrorEvent):void
        {
            this.cleanupServerListLoader((_arg_1.target as URLLoader));
            trace(("[Game] ERR server list refresh security: " + _arg_1.text));
            this.rootClass.mcLogin.gotoAndStop("Servers");
        }

        private function onIDClick(_arg_1:MouseEvent):void
        {
            navigateToURL(new URLRequest(("https://www.facebook.com/profile.php?id=" + this.objLogin.FBID)), "_blank");
        }

        private function onFBLogoutClick(_arg_1:MouseEvent):void
        {
            FacebookConnect.Logout();
            MovieClip(parent).gotoAndPlay("Login");
        }

        private function onHelpClick(_arg_1:MouseEvent):void
        {
            navigateToURL(new URLRequest("https://www.aq.com/help/"), "_blank");
        }

        private function onManageClick(_arg_1:MouseEvent):void
        {
            navigateToURL(new URLRequest("https://account.aq.com/"), "_blank");
        }

        private function onBackClick(_arg_1:MouseEvent):*
        {
            this.rootClass.gotoAndPlay("Login");
        }

        private function onLegendClick(_arg_1:MouseEvent):void
        {
            if (((_arg_1.target == this.legend) && (this.legend.btnBack.getRect(this.legend).contains(this.legend.mouseX, this.legend.mouseY))))
            {
                this.onBackClick(_arg_1);
            };
        }

        private function onServerClick(_arg_1:MouseEvent):*
        {
            var _local_2:ModalMC;
            var _local_3:Object;
            var _local_4:*;
            this.rootClass.showTracking("4");
            if (!this.rootClass.serialCmdMode)
            {
                _local_4 = MovieClip(_arg_1.currentTarget);
                if (_local_4.obj.bOnline == 0)
                {
                    this.rootClass.MsgBox.notify("Server currently offline!");
                }
                else
                {
                    if (_local_4.obj.iCount >= _local_4.obj.iMax)
                    {
                        this.rootClass.MsgBox.notify("Server is Full!");
                    }
                    else
                    {
                        if (((_local_4.obj.iChat > 0) && (this.objLogin.bCCOnly == 1)))
                        {
                            this.rootClass.MsgBox.notify("Account Restricted to Moglin Sage Server Only.");
                        }
                        else
                        {
                            if ((((_local_4.obj.iChat > 0) && (this.objLogin.iAge < 13)) && (this.objLogin.iUpgDays < 0)))
                            {
                                this.rootClass.MsgBox.notify("Ask your parent to upgrade your account in order to play on chat enabled servers.");
                            }
                            else
                            {
                                if (((_local_4.obj.bUpg == 1) && (this.objLogin.iUpgDays < 0)))
                                {
                                    _local_2 = new ModalMC();
                                    _local_3 = {};
                                    _local_3.strBody = "Member Server! Do you want to upgrade your account to access this premium server now?";
                                    _local_3.params = {};
                                    _local_3.callback = this.onModalClickUpgrade;
                                    _local_3.glow = "white,medium";
                                    _local_3.btns = "dual";
                                    this.rootClass.mcLogin.ModalStack.addChild(_local_2);
                                    _local_2.init(_local_3);
                                }
                                else
                                {
                                    if ((_local_4.obj.iMax % 2) > 0)
                                    {
                                        _local_2 = new ModalMC();
                                        _local_3 = {};
                                        _local_3.strBody = "Testing Server! Do you want to switch to the testing game client?";
                                        _local_3.params = {};
                                        _local_3.callback = this.onModalClickTest;
                                        _local_3.glow = "white,medium";
                                        _local_3.btns = "dual";
                                        this.rootClass.mcLogin.ModalStack.addChild(_local_2);
                                        _local_2.init(_local_3);
                                    }
                                    else
                                    {
                                        if (((_local_4.obj.iLevel > 0) && (this.objLogin.iEmailStatus <= 2)))
                                        {
                                            _local_2 = new ModalMC();
                                            _local_3 = {};
                                            _local_3.strBody = "This server requires a confirmed email address.";
                                            _local_3.params = {};
                                            _local_3.glow = "red,medium";
                                            _local_3.btns = "mono";
                                            this.rootClass.mcLogin.ModalStack.addChild(_local_2);
                                            _local_2.init(_local_3);
                                        }
                                        else
                                        {
                                            this.rootClass.objServerInfo = _local_4.obj;
                                            this.rootClass.chatF.iChat = _local_4.obj.iChat;
                                            this.fClose();
                                            this.rootClass.connectTo(_local_4.obj.sIP, _local_4.obj.iPort);
                                        };
                                    };
                                };
                            };
                        };
                    };
                };
            };
        }

        private function onMouseOver(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            if (((_local_2.obj.bOnline > 0) && (!(_local_2.frame.currentLabel == "in"))))
            {
                _local_2.frame.gotoAndPlay("in");
            };
        }

        private function onMouseOut(_arg_1:MouseEvent):*
        {
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            if (((_local_2.obj.bOnline > 0) && (_local_2.frame.currentLabel == "in")))
            {
                _local_2.frame.gotoAndPlay("out");
            };
        }

        private function onModalClickUpgrade(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                navigateToURL(new URLRequest("https://aq.com/order-now/direct"), "_blank");
            };
        }

        private function onModalClickPTR(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.fClose();
            };
        }

        private function onModalClickTest(_arg_1:Object):void
        {
        }

        private function onLiveLinkClick(_arg_1:MouseEvent):*
        {
            this.fClose();
        }

        public function fClose():void
        {
            this.killModals();
        }

        private function killModals():void
        {
            var _local_2:MovieClip;
            var _local_1:MovieClip = this.rootClass.mcLogin.ModalStack;
            var _local_3:int;
            while (_local_3 < _local_1.numChildren)
            {
                _local_2 = (_local_1.getChildAt(_local_3) as MovieClip);
                if (("fClose" in _local_2))
                {
                    _local_2.fClose();
                };
                _local_3++;
            };
        }

        public function getServerTabByIP(_arg_1:String):MovieClip
        {
            var _local_2:* = numChildren;
            var _local_3:* = null;
            var _local_4:int;
            while (_local_4 < _local_2)
            {
                _local_3 = getChildAt(_local_4);
                if ((((_local_3.constructor.toString().indexOf("MCServerItem") > -1) && (!(MovieClip(_local_3).obj == null))) && (_local_3.obj.sIP == _arg_1)))
                {
                    return (MovieClip(_local_3));
                };
                _local_4++;
            };
            return (null);
        }

        private function whiteList(_arg_1:Array, _arg_2:Array, _arg_3:Boolean=false):Array
        {
            var _local_5:Boolean;
            var _local_6:int;
            var _local_4:Array = [];
            if (_arg_1.length > 0)
            {
                _local_6 = 0;
                while (_local_6 < _arg_1.length)
                {
                    _local_5 = false;
                    if (((_arg_2.length == 0) || (_arg_2.indexOf(_arg_1[_local_6].sIP) > -1)))
                    {
                        _local_5 = true;
                        if (((_arg_3) && (this.rootClass.objLogin.iUpgDays < 1)))
                        {
                            _local_5 = false;
                        };
                    };
                    if (_local_5)
                    {
                        _local_4.push(_arg_1[_local_6]);
                    };
                    _local_6++;
                };
            };
            return (_local_4);
        }

        private function ccWhiteList(_arg_1:Array, _arg_2:String):Array
        {
            if (_arg_2 == "")
            {
                return (_arg_1);
            };
            var _local_3:Array = [];
            var _local_4:uint;
            while (_local_4 < _arg_1.length)
            {
                if ((((_arg_1[_local_4].sLang == _arg_2) || (_arg_1[_local_4].bUpg == 1)) || (_arg_1[_local_4].sLang == "it")))
                {
                    _local_3.push(_arg_1[_local_4]);
                }
                else
                {
                    this.iTotal = (this.iTotal + int(this.arrServers[_local_4].iCount));
                };
                _local_4++;
            };
            return (_local_3);
        }

        private function sortServers(_arg_1:Array, _arg_2:String):Array
        {
            var _local_3:Object = {
                "upg":[],
                "it":[]
            };
            _local_3[_arg_2] = [];
            var _local_4:uint;
            while (_local_4 < _arg_1.length)
            {
                switch (_arg_1[_local_4].sLang)
                {
                    case "ph":
                    case "pt":
                    case "it":
                        _local_3[_arg_1[_local_4].sLang].push(_arg_1[_local_4]);
                        break;
                    default:
                        _local_3["upg"].push(_arg_1[_local_4]);
                };
                _local_4++;
            };
            var _local_5:Array = [];
            _local_5 = this.pushServers(_local_5, "it", _local_3);
            _local_5 = this.pushServers(_local_5, "upg", _local_3);
            _local_5 = this.pushServers(_local_5, _arg_2, _local_3);
            return (_local_5);
        }

        private function pushServers(_arg_1:Array, _arg_2:String, _arg_3:Object):Array
        {
            var _local_4:uint;
            while (_local_4 < _arg_3[_arg_2].length)
            {
                _arg_1.push(_arg_3[_arg_2][_local_4]);
                _local_4++;
            };
            return (_arg_1);
        }

        internal function frame1():*
        {
            visible = false;
        }

        internal function frame2():*
        {
            visible = true;
            stop();
        }


    }
}//package 

