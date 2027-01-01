// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//it.gotoandplay.smartfoxserver.SmartFoxClient

package it.gotoandplay.smartfoxserver
{
    import flash.events.EventDispatcher;
    import __AS3__.vec.Vector;
    import flash.utils.Timer;
    import it.gotoandplay.smartfoxserver.handlers.SysHandler;
    import it.gotoandplay.smartfoxserver.handlers.ExtHandler;
    import flash.net.Socket;
    import flash.utils.ByteArray;
    import it.gotoandplay.smartfoxserver.http.HttpConnection;
    import flash.net.URLLoader;
    import it.gotoandplay.smartfoxserver.data.Room;
    import it.gotoandplay.smartfoxserver.data.User;
    import flash.net.FileReference;
    import flash.events.Event;
    import flash.events.IOErrorEvent;
    import it.gotoandplay.smartfoxserver.handlers.IMessageHandler;
    import it.gotoandplay.smartfoxserver.http.HttpEvent;
    import flash.events.TimerEvent;
    import flash.events.ErrorEvent;
    import flash.events.SecurityErrorEvent;
    import flash.events.*;
    import flash.system.*;
    import flash.net.*;
    import __AS3__.vec.*;
    import it.gotoandplay.smartfoxserver.util.*;
    import flash.utils.*;
    import it.gotoandplay.smartfoxserver.handlers.*;
    import it.gotoandplay.smartfoxserver.http.*;

    public class SmartFoxClient extends EventDispatcher 
    {

        private static const EOM:int = 0;
        private static const MSG_XML:String = "<";
        private static const MSG_JSON:String = "{";
        private static var MSG_STR:String = "%";
        private static var MIN_POLL_SPEED:Number = 0;
        private static var DEFAULT_POLL_SPEED:Number = 750;
        private static var MAX_POLL_SPEED:Number = 10000;
        private static var HTTP_POLL_REQUEST:String = "poll";
        public static const MODMSG_TO_USER:String = "u";
        public static const MODMSG_TO_ROOM:String = "r";
        public static const MODMSG_TO_ZONE:String = "z";
        public static const XTMSG_TYPE_XML:String = "xml";
        public static const XTMSG_TYPE_STR:String = "str";
        public static const XTMSG_TYPE_JSON:String = "json";
        public static const CONNECTION_MODE_DISCONNECTED:String = "disconnected";
        public static const CONNECTION_MODE_SOCKET:String = "socket";
        public static const CONNECTION_MODE_HTTP:String = "http";
        private static const RS_LIVE:int = 0;
        private static const RS_GAP:int = 1;
        private static const RS_DIAL:int = 2;
        private static const RS_WAIT:int = 3;
        private static const RS_OUT_CAP:int = 0x40000;
        private static const RS_TRY_MAX:int = 5000;
        private static const RS_DELAYS:Array = [250, 500, 1000, 2000, 4000];
        private static var b64:Vector.<int>;

        public var sfsOS:String = Capabilities.os.toLowerCase();
        public var onLinux:Boolean = ((sfsOS.indexOf("linux") > -1) ? true : false);
        private var roomList:Array;
        private var connected:Boolean;
        private var discGen:int = 0;
        private var benchStartTime:int;
        private var rsTok:String;
        private var rsGrace:int;
        private var rsRx:int;
        private var rsTx:int;
        private var rsAcked:int;
        private var rsTold:int;
        private var rsOut:Array = [];
        private var rsOutBytes:int;
        private var rsGen:int;
        private var rsState:int = 0;
        private var rsEnded:Boolean;
        private var rsLastRecv:int;
        private var rsLastTick:int;
        private var rsPinged:Boolean;
        private var rsStall:Boolean;
        private var rsDeadline:int;
        private var rsTry:int;
        private var rsTryStart:int;
        private var rsWaitId:uint;
        private var rsTimer:Timer;
        private var rsUpAt:int;
        private var sysHandler:SysHandler;
        private var extHandler:ExtHandler;
        private var majVersion:Number;
        private var minVersion:Number;
        private var subVersion:Number;
        private var messageHandlers:Array;
        private var socketConnection:Socket;
        private var byteBuffer:ByteArray;
        private var socketChunk:ByteArray = new ByteArray();
        private var autoConnectOnConfigSuccess:Boolean = false;
        public var ipAddress:String;
        public var port:int = 9339;
        public var defaultZone:String;
        private var isHttpMode:Boolean = false;
        private var _httpPollSpeed:int = DEFAULT_POLL_SPEED;
        private var httpConnection:HttpConnection;
        public var blueBoxIpAddress:String;
        public var blueBoxPort:Number = 0;
        public var smartConnect:Boolean = true;
        public var buddyList:Array;
        public var myBuddyVars:Array;
        public var debug:Boolean;
        public var myUserId:int;
        public var myUserName:String;
        public var playerId:int;
        public var amIModerator:Boolean;
        public var activeRoomId:int;
        public var changingRoom:Boolean;
        public var httpPort:int = 8080;
        public var properties:Object = null;

        public function SmartFoxClient(_arg_1:Boolean=false)
        {
            this.majVersion = 1;
            this.minVersion = 5;
            this.subVersion = 7;
            this.activeRoomId = -1;
            this.debug = _arg_1;
            this.messageHandlers = [];
            this.setupMessageHandlers();
            this.socketConnection = new Socket();
            this.socketConnection.addEventListener(Event.CONNECT, this.handleSocketConnection);
            this.socketConnection.addEventListener(Event.CLOSE, this.handleSocketDisconnection);
            this.socketConnection.addEventListener(ProgressEvent.SOCKET_DATA, this.handleSocketData);
            this.socketConnection.addEventListener(IOErrorEvent.IO_ERROR, this.handleIOError);
            this.socketConnection.addEventListener(IOErrorEvent.NETWORK_ERROR, this.handleIOError);
            this.socketConnection.addEventListener(SecurityErrorEvent.SECURITY_ERROR, this.handleSecurityError);
            this.httpConnection = new HttpConnection();
            this.httpConnection.addEventListener(HttpEvent.onHttpConnect, this.handleHttpConnect);
            this.httpConnection.addEventListener(HttpEvent.onHttpClose, this.handleHttpClose);
            this.httpConnection.addEventListener(HttpEvent.onHttpData, this.handleHttpData);
            this.httpConnection.addEventListener(HttpEvent.onHttpError, this.handleHttpError);
            this.byteBuffer = new ByteArray();
        }

        private static function unpack(_arg_1:String):String
        {
            var _local_6:int;
            var _local_7:String;
            var _local_8:int;
            if (b64 == null)
            {
                b64 = new Vector.<int>(0x0100, true);
                _local_7 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
                _local_8 = 0;
                while (_local_8 < 64)
                {
                    b64[_local_7.charCodeAt(_local_8)] = _local_8;
                    _local_8++;
                };
            };
            var _local_2:int = _arg_1.length;
            while (((_local_2 > 1) && (_arg_1.charCodeAt((_local_2 - 1)) == 61)))
            {
                _local_2--;
            };
            var _local_3:ByteArray = new ByteArray();
            _local_3.length = (int((((_local_2 - 1) * 3) / 4)) + 3);
            var _local_4:int;
            var _local_5:int = 1;
            while ((_local_5 + 3) < _local_2)
            {
                _local_6 = ((((b64[_arg_1.charCodeAt(_local_5)] << 18) | (b64[_arg_1.charCodeAt((_local_5 + 1))] << 12)) | (b64[_arg_1.charCodeAt((_local_5 + 2))] << 6)) | b64[_arg_1.charCodeAt((_local_5 + 3))]);
                var _local_9:* = _local_4++;
                _local_3[_local_9] = (_local_6 >> 16);
                var _local_10:* = _local_4++;
                _local_3[_local_10] = ((_local_6 >> 8) & 0xFF);
                var _local_11:* = _local_4++;
                _local_3[_local_11] = (_local_6 & 0xFF);
                _local_5 = (_local_5 + 4);
            };
            if ((_local_2 - _local_5) == 2)
            {
                _local_6 = ((b64[_arg_1.charCodeAt(_local_5)] << 18) | (b64[_arg_1.charCodeAt((_local_5 + 1))] << 12));
                _local_9 = _local_4++;
                _local_3[_local_9] = (_local_6 >> 16);
            }
            else
            {
                if ((_local_2 - _local_5) == 3)
                {
                    _local_6 = (((b64[_arg_1.charCodeAt(_local_5)] << 18) | (b64[_arg_1.charCodeAt((_local_5 + 1))] << 12)) | (b64[_arg_1.charCodeAt((_local_5 + 2))] << 6));
                    _local_9 = _local_4++;
                    _local_3[_local_9] = (_local_6 >> 16);
                    _local_10 = _local_4++;
                    _local_3[_local_10] = ((_local_6 >> 8) & 0xFF);
                };
            };
            _local_3.length = _local_4;
            _local_3.uncompress();
            _local_3.position = 0;
            return (_local_3.readUTFBytes(_local_3.length));
        }


        public function get rawProtocolSeparator():String
        {
            return (MSG_STR);
        }

        public function set rawProtocolSeparator(_arg_1:String):void
        {
            if (((!(_arg_1 == "<")) && (!(_arg_1 == "{"))))
            {
                MSG_STR = _arg_1;
            };
        }

        public function get isConnected():Boolean
        {
            return (this.connected);
        }

        public function set isConnected(_arg_1:Boolean):void
        {
            this.connected = _arg_1;
        }

        public function get httpPollSpeed():int
        {
            return (this._httpPollSpeed);
        }

        public function set httpPollSpeed(_arg_1:int):void
        {
            if (((_arg_1 >= 0) && (_arg_1 <= 10000)))
            {
                this._httpPollSpeed = _arg_1;
            };
        }

        public function loadConfig(_arg_1:String="config.xml", _arg_2:Boolean=true):void
        {
            this.autoConnectOnConfigSuccess = _arg_2;
            var _local_3:URLLoader = new URLLoader();
            _local_3.addEventListener(Event.COMPLETE, this.onConfigLoadSuccess);
            _local_3.addEventListener(IOErrorEvent.IO_ERROR, this.onConfigLoadFailure);
            _local_3.load(new URLRequest(_arg_1));
        }

        public function getConnectionMode():String
        {
            var _local_1:String = CONNECTION_MODE_DISCONNECTED;
            if (this.isConnected)
            {
                if (this.isHttpMode)
                {
                    _local_1 = CONNECTION_MODE_HTTP;
                }
                else
                {
                    _local_1 = CONNECTION_MODE_SOCKET;
                };
            };
            return (_local_1);
        }

        public function connect(_arg_1:String, _arg_2:int=9339):void
        {
            if (!this.connected)
            {
                this.rsReset();
                this.initialize();
                this.ipAddress = _arg_1;
                this.port = _arg_2;
                this.setupSocketListeners();
                this.socketConnection.timeout = 20000;
                this.socketConnection.connect(_arg_1, _arg_2);
            }
            else
            {
                this.debugMessage("*** ALREADY CONNECTED ***");
            };
        }

        private function setupSocketListeners():void
        {
            this.socketConnection.removeEventListener(Event.CONNECT, this.handleSocketConnection);
            this.socketConnection.removeEventListener(Event.CLOSE, this.handleSocketDisconnection);
            this.socketConnection.removeEventListener(ProgressEvent.SOCKET_DATA, this.handleSocketData);
            this.socketConnection.removeEventListener(IOErrorEvent.IO_ERROR, this.handleIOError);
            this.socketConnection.removeEventListener(IOErrorEvent.NETWORK_ERROR, this.handleIOError);
            this.socketConnection.removeEventListener(SecurityErrorEvent.SECURITY_ERROR, this.handleSecurityError);
            this.socketConnection.addEventListener(Event.CONNECT, this.handleSocketConnection);
            this.socketConnection.addEventListener(Event.CLOSE, this.handleSocketDisconnection);
            this.socketConnection.addEventListener(ProgressEvent.SOCKET_DATA, this.handleSocketData);
            this.socketConnection.addEventListener(IOErrorEvent.IO_ERROR, this.handleIOError);
            this.socketConnection.addEventListener(IOErrorEvent.NETWORK_ERROR, this.handleIOError);
            this.socketConnection.addEventListener(SecurityErrorEvent.SECURITY_ERROR, this.handleSecurityError);
        }

        public function disconnect():void
        {
            var _local_1:Boolean = ((!(this.rsTok == null)) && (!(this.rsState == RS_LIVE)));
            if (((!(this.rsTok == null)) && ((this.rsState == RS_LIVE) || (this.rsState == RS_WAIT))))
            {
                this.rsSend("~b");
            };
            this.rsReset();
            this.connected = false;
            this.discGen++;
            if (_local_1)
            {
                this.rsKill();
            }
            else
            {
                if (!this.isHttpMode)
                {
                    this.socketConnection.close();
                }
                else
                {
                    this.httpConnection.close();
                };
            };
            this.cleanupSocketListeners();
            this.sysHandler.dispatchDisconnection();
        }

        private function cleanupSocketListeners():void
        {
            if (this.socketConnection != null)
            {
                this.socketConnection.removeEventListener(Event.CONNECT, this.handleSocketConnection);
                this.socketConnection.removeEventListener(Event.CLOSE, this.handleSocketDisconnection);
                this.socketConnection.removeEventListener(ProgressEvent.SOCKET_DATA, this.handleSocketData);
                this.socketConnection.removeEventListener(IOErrorEvent.IO_ERROR, this.handleIOError);
                this.socketConnection.removeEventListener(IOErrorEvent.NETWORK_ERROR, this.handleIOError);
                this.socketConnection.removeEventListener(SecurityErrorEvent.SECURITY_ERROR, this.handleSecurityError);
            };
            if (this.httpConnection != null)
            {
                this.httpConnection.removeEventListener(HttpEvent.onHttpConnect, this.handleHttpConnect);
                this.httpConnection.removeEventListener(HttpEvent.onHttpClose, this.handleHttpClose);
                this.httpConnection.removeEventListener(HttpEvent.onHttpData, this.handleHttpData);
                this.httpConnection.removeEventListener(HttpEvent.onHttpError, this.handleHttpError);
            };
        }

        public function addBuddy(_arg_1:String):void
        {
            var _local_2:String;
            if (((!(_arg_1 == this.myUserName)) && (!(this.checkBuddyDuplicates(_arg_1)))))
            {
                _local_2 = (("<n>" + _arg_1) + "</n>");
                this.send({"t":"sys"}, "addB", -1, _local_2);
            };
        }

        public function autoJoin():void
        {
            if (!this.checkRoomList())
            {
                return;
            };
            var _local_1:Object = {"t":"sys"};
            this.send(_local_1, "autoJoin", ((this.activeRoomId) ? this.activeRoomId : -1), "");
        }

        public function clearBuddyList():void
        {
            this.buddyList = [];
            this.send({"t":"sys"}, "clearB", -1, "");
            var _local_1:Object = {};
            _local_1.list = this.buddyList;
            var _local_2:SFSEvent = new SFSEvent(SFSEvent.onBuddyList, _local_1);
            dispatchEvent(_local_2);
        }

        public function createRoom(_arg_1:Object, _arg_2:int=-1):void
        {
            var _local_10:String;
            if (((!(this.checkRoomList())) || (!(this.checkJoin()))))
            {
                return;
            };
            if (_arg_2 == -1)
            {
                _arg_2 = this.activeRoomId;
            };
            var _local_3:Object = {"t":"sys"};
            var _local_4:String = ((_arg_1.isGame) ? "1" : "0");
            var _local_5:* = "1";
            var _local_6:String = ((_arg_1.maxUsers == null) ? "0" : String(_arg_1.maxUsers));
            var _local_7:String = ((_arg_1.maxSpectators == null) ? "0" : String(_arg_1.maxSpectators));
            var _local_8:String = ((_arg_1.joinAsSpectator) ? "1" : "0");
            if (((_arg_1.isGame) && (!(_arg_1.exitCurrentRoom == null))))
            {
                _local_5 = ((_arg_1.exitCurrentRoom) ? "1" : "0");
            };
            var _local_9:* = (((((((("<room tmp='1' gam='" + _local_4) + "' spec='") + _local_7) + "' exit='") + _local_5) + "' jas='") + _local_8) + "'>");
            _local_9 = (_local_9 + (("<name><![CDATA[" + ((_arg_1.name == null) ? "" : _arg_1.name)) + "]]></name>"));
            _local_9 = (_local_9 + (("<pwd><![CDATA[" + ((_arg_1.password == null) ? "" : _arg_1.password)) + "]]></pwd>"));
            _local_9 = (_local_9 + (("<max>" + _local_6) + "</max>"));
            if (_arg_1.uCount != null)
            {
                _local_9 = (_local_9 + (("<uCnt>" + ((_arg_1.uCount) ? "1" : "0")) + "</uCnt>"));
            };
            if (_arg_1.extension != null)
            {
                _local_9 = (_local_9 + ("<xt n='" + _arg_1.extension.name));
                _local_9 = (_local_9 + (("' s='" + _arg_1.extension.script) + "' />"));
            };
            if (_arg_1.vars == null)
            {
                _local_9 = (_local_9 + "<vars></vars>");
            }
            else
            {
                _local_9 = (_local_9 + "<vars>");
                for (_local_10 in _arg_1.vars)
                {
                    _local_9 = (_local_9 + this.getXmlRoomVariable(_arg_1.vars[_local_10]));
                };
                _local_9 = (_local_9 + "</vars>");
            };
            _local_9 = (_local_9 + "</room>");
            this.send(_local_3, "createRoom", _arg_2, _local_9);
        }

        public function getAllRooms():Array
        {
            return (this.roomList);
        }

        public function getBuddyByName(_arg_1:String):Object
        {
            var _local_2:Object;
            for each (_local_2 in this.buddyList)
            {
                if (_local_2.name == _arg_1)
                {
                    return (_local_2);
                };
            };
            return (null);
        }

        public function getBuddyById(_arg_1:int):Object
        {
            var _local_2:Object;
            for each (_local_2 in this.buddyList)
            {
                if (_local_2.id == _arg_1)
                {
                    return (_local_2);
                };
            };
            return (null);
        }

        public function getBuddyRoom(_arg_1:Object):void
        {
            if (_arg_1.id != -1)
            {
                this.send({"t":"sys"}, "roomB", -1, (("<b id='" + _arg_1.id) + "' />"));
            };
        }

        public function getRoom(_arg_1:int):Room
        {
            if (!this.checkRoomList())
            {
                return (null);
            };
            return (this.roomList[_arg_1]);
        }

        public function getRoomByName(_arg_1:String):Room
        {
            var _local_3:Room;
            if (!this.checkRoomList())
            {
                return (null);
            };
            var _local_2:Room;
            for each (_local_3 in this.roomList)
            {
                if (_local_3.getName() == _arg_1)
                {
                    _local_2 = _local_3;
                    break;
                };
            };
            return (_local_2);
        }

        public function getRoomList():void
        {
            var _local_1:Object = {"t":"sys"};
            this.send(_local_1, "getRmList", this.activeRoomId, "");
        }

        public function getActiveRoom():Room
        {
            if (((!(this.checkRoomList())) || (!(this.checkJoin()))))
            {
                return (null);
            };
            return (this.roomList[this.activeRoomId]);
        }

        public function getRandomKey():void
        {
            this.send({"t":"sys"}, "rndK", -1, "");
        }

        public function getUploadPath():String
        {
            return (((("https://" + this.ipAddress) + ":") + this.httpPort) + "/default/uploads/");
        }

        public function getVersion():String
        {
            return ((((this.majVersion + ".") + this.minVersion) + ".") + this.subVersion);
        }

        public function joinRoom(_arg_1:*, _arg_2:String="", _arg_3:Boolean=false, _arg_4:Boolean=false, _arg_5:int=-1):void
        {
            var _local_8:Room;
            var _local_9:Object;
            var _local_10:String;
            var _local_11:int;
            var _local_12:String;
            if (!this.checkRoomList())
            {
                return;
            };
            var _local_6:int = -1;
            var _local_7:int = ((_arg_3) ? 1 : 0);
            if (!this.changingRoom)
            {
                if (typeof(_arg_1) == "number")
                {
                    _local_6 = int(_arg_1);
                }
                else
                {
                    if (typeof(_arg_1) == "string")
                    {
                        for each (_local_8 in this.roomList)
                        {
                            if (_local_8.getName() == _arg_1)
                            {
                                _local_6 = _local_8.getId();
                                break;
                            };
                        };
                    };
                };
                if (_local_6 != -1)
                {
                    _local_9 = {"t":"sys"};
                    _local_10 = ((_arg_4) ? "0" : "1");
                    _local_11 = ((_arg_5 > -1) ? _arg_5 : this.activeRoomId);
                    if (this.activeRoomId == -1)
                    {
                        _local_10 = "0";
                        _local_11 = -1;
                    };
                    _local_12 = (((((((((("<room id='" + _local_6) + "' pwd='") + _arg_2) + "' spec='") + _local_7) + "' leave='") + _local_10) + "' old='") + _local_11) + "' />");
                    this.send(_local_9, "joinRoom", this.activeRoomId, _local_12);
                    this.changingRoom = true;
                }
                else
                {
                    this.debugMessage("SmartFoxError: requested room to join does not exist!");
                };
            };
        }

        public function leaveRoom(_arg_1:int):void
        {
            if (((!(this.checkRoomList())) || (!(this.checkJoin()))))
            {
                return;
            };
            var _local_2:Object = {"t":"sys"};
            var _local_3:* = (("<rm id='" + _arg_1) + "' />");
            this.send(_local_2, "leaveRoom", _arg_1, _local_3);
        }

        public function loadBuddyList():void
        {
            this.send({"t":"sys"}, "loadB", -1, "");
        }

        public function login(_arg_1:String, _arg_2:String, _arg_3:String):void
        {
            var _local_4:Object = {"t":"sys"};
            var _local_5:* = (((((("<login z='" + _arg_1) + "'><nick><![CDATA[") + _arg_2) + "]]></nick><pword><![CDATA[") + _arg_3) + "]]></pword></login>");
            this.send(_local_4, "login", 0, _local_5);
        }

        public function logout():void
        {
            var _local_1:Object = {"t":"sys"};
            this.send(_local_1, "logout", -1, "");
        }

        public function removeBuddy(_arg_1:String):void
        {
            var _local_3:Object;
            var _local_4:String;
            var _local_5:Object;
            var _local_6:String;
            var _local_7:Object;
            var _local_8:SFSEvent;
            var _local_2:Boolean;
            for (_local_4 in this.buddyList)
            {
                _local_3 = this.buddyList[_local_4];
                if (_local_3.name == _arg_1)
                {
                    delete this.buddyList[_local_4];
                    _local_2 = true;
                    break;
                };
            };
            if (_local_2)
            {
                _local_5 = {"t":"sys"};
                _local_6 = (("<n>" + _arg_1) + "</n>");
                this.send(_local_5, "remB", -1, _local_6);
                _local_7 = {};
                _local_7.list = this.buddyList;
                _local_8 = new SFSEvent(SFSEvent.onBuddyList, _local_7);
                dispatchEvent(_local_8);
            };
        }

        public function roundTripBench():void
        {
            this.benchStartTime = getTimer();
            this.send({"t":"sys"}, "roundTrip", this.activeRoomId, "");
        }

        public function sendBuddyPermissionResponse(_arg_1:Boolean, _arg_2:String):void
        {
            var _local_3:Object = {"t":"sys"};
            var _local_4:* = (((("<n res='" + ((_arg_1) ? "g" : "r")) + "'>") + _arg_2) + "</n>");
            this.send(_local_3, "bPrm", -1, _local_4);
        }

        public function sendPublicMessage(_arg_1:String, _arg_2:int=-1):void
        {
            if (((!(this.checkRoomList())) || (!(this.checkJoin()))))
            {
                return;
            };
            if (_arg_2 == -1)
            {
                _arg_2 = this.activeRoomId;
            };
            var _local_3:Object = {"t":"sys"};
            var _local_4:* = (("<txt><![CDATA[" + Entities.encodeEntities(_arg_1)) + "]]></txt>");
            this.send(_local_3, "pubMsg", _arg_2, _local_4);
        }

        public function sendPrivateMessage(_arg_1:String, _arg_2:int, _arg_3:int=-1):void
        {
            if (((!(this.checkRoomList())) || (!(this.checkJoin()))))
            {
                return;
            };
            if (_arg_3 == -1)
            {
                _arg_3 = this.activeRoomId;
            };
            var _local_4:Object = {"t":"sys"};
            var _local_5:* = (((("<txt rcp='" + _arg_2) + "'><![CDATA[") + Entities.encodeEntities(_arg_1)) + "]]></txt>");
            this.send(_local_4, "prvMsg", _arg_3, _local_5);
        }

        public function sendModeratorMessage(_arg_1:String, _arg_2:String, _arg_3:int=-1):void
        {
            if (((!(this.checkRoomList())) || (!(this.checkJoin()))))
            {
                return;
            };
            var _local_4:Object = {"t":"sys"};
            var _local_5:* = (((((("<txt t='" + _arg_2) + "' id='") + _arg_3) + "'><![CDATA[") + Entities.encodeEntities(_arg_1)) + "]]></txt>");
            this.send(_local_4, "modMsg", this.activeRoomId, _local_5);
        }

        public function sendObject(_arg_1:Object, _arg_2:int=-1):void
        {
            if (((!(this.checkRoomList())) || (!(this.checkJoin()))))
            {
                return;
            };
            if (_arg_2 == -1)
            {
                _arg_2 = this.activeRoomId;
            };
            var _local_3:* = (("<![CDATA[" + ObjectSerializer.getInstance().serialize(_arg_1)) + "]]>");
            var _local_4:Object = {"t":"sys"};
            this.send(_local_4, "asObj", _arg_2, _local_3);
        }

        public function sendObjectToGroup(_arg_1:Object, _arg_2:Array, _arg_3:int=-1):void
        {
            var _local_5:String;
            var _local_6:Object;
            var _local_7:String;
            if (((!(this.checkRoomList())) || (!(this.checkJoin()))))
            {
                return;
            };
            if (_arg_3 == -1)
            {
                _arg_3 = this.activeRoomId;
            };
            var _local_4:* = "";
            for (_local_5 in _arg_2)
            {
                if (!isNaN(_arg_2[_local_5]))
                {
                    _local_4 = (_local_4 + (_arg_2[_local_5] + ","));
                };
            };
            _local_4 = _local_4.substr(0, (_local_4.length - 1));
            _arg_1._$$_ = _local_4;
            _local_6 = {"t":"sys"};
            _local_7 = (("<![CDATA[" + ObjectSerializer.getInstance().serialize(_arg_1)) + "]]>");
            this.send(_local_6, "asObjG", _arg_3, _local_7);
        }

        public function sendXtMessage(_arg_1:String, _arg_2:String, _arg_3:*, _arg_4:String="xml", _arg_5:int=-1):void
        {
            var _local_6:Object;
            var _local_7:Object;
            var _local_8:String;
            var _local_9:String;
            var _local_10:Number;
            var _local_11:Object;
            var _local_12:Object;
            var _local_13:String;
            if (!this.isConnected)
            {
                trace(("[Net] ERR sendXtMessage: not connected, cmd " + _arg_2));
                return;
            };
            if (!this.checkRoomList())
            {
                return;
            };
            if (_arg_5 == -1)
            {
                _arg_5 = this.activeRoomId;
            };
            if (_arg_4 == XTMSG_TYPE_XML)
            {
                _local_6 = {"t":"xt"};
                _local_7 = {
                    "name":_arg_1,
                    "cmd":_arg_2,
                    "param":_arg_3
                };
                _local_8 = (("<![CDATA[" + ObjectSerializer.getInstance().serialize(_local_7)) + "]]>");
                this.send(_local_6, "xtReq", _arg_5, _local_8);
            }
            else
            {
                if (_arg_4 == XTMSG_TYPE_STR)
                {
                    _local_9 = ((((((((MSG_STR + "xt") + MSG_STR) + _arg_1) + MSG_STR) + _arg_2) + MSG_STR) + _arg_5) + MSG_STR);
                    _local_10 = 0;
                    while (_local_10 < _arg_3.length)
                    {
                        _local_9 = (_local_9 + (((_arg_3[_local_10] == null) ? "" : _arg_3[_local_10]) + MSG_STR));
                        _local_10++;
                    };
                    this.sendString(_local_9);
                }
                else
                {
                    if (_arg_4 == XTMSG_TYPE_JSON)
                    {
                        _local_11 = {};
                        _local_11.x = _arg_1;
                        _local_11.c = _arg_2;
                        _local_11.r = _arg_5;
                        _local_11.p = _arg_3;
                        _local_12 = {};
                        _local_12.t = "xt";
                        _local_12.b = _local_11;
                        _local_13 = JSON.stringify(_local_12);
                        this.sendJson(_local_13);
                    };
                };
            };
        }

        public function setBuddyBlockStatus(_arg_1:String, _arg_2:Boolean):void
        {
            var _local_4:String;
            var _local_5:Object;
            var _local_6:SFSEvent;
            var _local_3:Object = this.getBuddyByName(_arg_1);
            if (_local_3 != null)
            {
                if (_local_3.isBlocked != _arg_2)
                {
                    _local_3.isBlocked = _arg_2;
                    _local_4 = (((("<n x='" + ((_arg_2) ? "1" : "0")) + "'>") + _arg_1) + "</n>");
                    this.send({"t":"sys"}, "setB", -1, _local_4);
                    _local_5 = {};
                    _local_5.buddy = _local_3;
                    _local_6 = new SFSEvent(SFSEvent.onBuddyListUpdate, _local_5);
                    dispatchEvent(_local_6);
                };
            };
        }

        public function setBuddyVariables(_arg_1:Array):void
        {
            var _local_4:String;
            var _local_5:String;
            var _local_2:Object = {"t":"sys"};
            var _local_3:* = "<vars>";
            for (_local_4 in _arg_1)
            {
                _local_5 = _arg_1[_local_4];
                if (this.myBuddyVars[_local_4] != _local_5)
                {
                    this.myBuddyVars[_local_4] = _local_5;
                    _local_3 = (_local_3 + (((("<var n='" + _local_4) + "'><![CDATA[") + _local_5) + "]]></var>"));
                };
            };
            _local_3 = (_local_3 + "</vars>");
            this.send(_local_2, "setBvars", -1, _local_3);
        }

        public function setRoomVariables(_arg_1:Array, _arg_2:int=-1, _arg_3:Boolean=true):void
        {
            var _local_5:String;
            var _local_6:Object;
            if (((!(this.checkRoomList())) || (!(this.checkJoin()))))
            {
                return;
            };
            if (_arg_2 == -1)
            {
                _arg_2 = this.activeRoomId;
            };
            var _local_4:Object = {"t":"sys"};
            if (_arg_3)
            {
                _local_5 = "<vars>";
            }
            else
            {
                _local_5 = "<vars so='0'>";
            };
            for each (_local_6 in _arg_1)
            {
                _local_5 = (_local_5 + this.getXmlRoomVariable(_local_6));
            };
            _local_5 = (_local_5 + "</vars>");
            this.send(_local_4, "setRvars", _arg_2, _local_5);
        }

        public function setUserVariables(_arg_1:Object, _arg_2:int=-1):void
        {
            if (((!(this.checkRoomList())) || (!(this.checkJoin()))))
            {
                return;
            };
            if (_arg_2 == -1)
            {
                _arg_2 = this.activeRoomId;
            };
            var _local_3:Object = {"t":"sys"};
            var _local_4:Room = this.getActiveRoom();
            var _local_5:User = _local_4.getUser(this.myUserId);
            _local_5.setVariables(_arg_1);
            var _local_6:String = this.getXmlUserVariable(_arg_1);
            this.send(_local_3, "setUvars", _arg_2, _local_6);
        }

        public function switchSpectator(_arg_1:int=-1):void
        {
            if (((!(this.checkRoomList())) || (!(this.checkJoin()))))
            {
                return;
            };
            if (_arg_1 == -1)
            {
                _arg_1 = this.activeRoomId;
            };
            this.send({"t":"sys"}, "swSpec", _arg_1, "");
        }

        public function uploadFile(_arg_1:FileReference, _arg_2:int=-1, _arg_3:String="", _arg_4:int=-1):void
        {
            if (_arg_2 == -1)
            {
                _arg_2 = this.myUserId;
            };
            if (_arg_3 == "")
            {
                _arg_3 = this.myUserName;
            };
            if (_arg_4 == -1)
            {
                _arg_4 = this.httpPort;
            };
            _arg_1.upload(new URLRequest(((((((("https://" + this.ipAddress) + ":") + _arg_4) + "/default/Upload.py?id=") + _arg_2) + "&nick=") + _arg_3)));
            this.debugMessage(((((((("[UPLOAD]: https://" + this.ipAddress) + ":") + _arg_4) + "/default/Upload.py?id=") + _arg_2) + "&nick=") + _arg_3));
        }

        public function __logout():void
        {
            this.initialize(true);
        }

        public function sendString(_arg_1:String):void
        {
            if (this.debug)
            {
                this.debugMessage((("[Sending - STR]: " + _arg_1) + "\n"));
            };
            if (this.isHttpMode)
            {
                this.httpConnection.send(_arg_1);
            }
            else
            {
                this.writeToSocket(_arg_1);
            };
        }

        public function sendJson(_arg_1:String):void
        {
            if (this.debug)
            {
                this.debugMessage((("[Sending - JSON]: " + _arg_1) + "\n"));
            };
            if (this.isHttpMode)
            {
                this.httpConnection.send(_arg_1);
            }
            else
            {
                this.writeToSocket(_arg_1);
            };
        }

        public function getBenchStartTime():int
        {
            return (this.benchStartTime);
        }

        public function clearRoomList():void
        {
            this.roomList = [];
        }

        private function initialize(_arg_1:Boolean=false):void
        {
            this.changingRoom = false;
            this.amIModerator = false;
            this.playerId = -1;
            this.activeRoomId = -1;
            this.myUserId = -1;
            this.myUserName = "";
            this.roomList = [];
            this.buddyList = [];
            this.myBuddyVars = [];
            if (!_arg_1)
            {
                this.connected = false;
                this.isHttpMode = false;
            };
        }

        private function onConfigLoadSuccess(_arg_1:Event):void
        {
            var _local_4:SFSEvent;
            var _local_2:URLLoader = (_arg_1.target as URLLoader);
            var _local_3:XML = new XML(_local_2.data);
            this.ipAddress = (this.blueBoxIpAddress = _local_3.ip);
            this.port = int(_local_3.port);
            this.defaultZone = _local_3.zone;
            if (_local_3.blueBoxIpAddress != undefined)
            {
                this.blueBoxIpAddress = _local_3.blueBoxIpAddress;
            };
            if (_local_3.blueBoxPort != undefined)
            {
                this.blueBoxPort = _local_3.blueBoxPort;
            };
            if (_local_3.debug != undefined)
            {
                this.debug = ((_local_3.debug.toLowerCase() == "true") ? true : false);
            };
            if (_local_3.smartConnect != undefined)
            {
                this.smartConnect = ((_local_3.smartConnect.toLowerCase() == "true") ? true : false);
            };
            if (_local_3.httpPort != undefined)
            {
                this.httpPort = int(_local_3.httpPort);
            };
            if (_local_3.httpPollSpeed != undefined)
            {
                this.httpPollSpeed = int(_local_3.httpPollSpeed);
            };
            if (_local_3.rawProtocolSeparator != undefined)
            {
                this.rawProtocolSeparator = _local_3.rawProtocolSeparator;
            };
            if (this.autoConnectOnConfigSuccess)
            {
                this.connect(this.ipAddress, this.port);
            }
            else
            {
                _local_4 = new SFSEvent(SFSEvent.onConfigLoadSuccess, {});
                dispatchEvent(_local_4);
            };
        }

        private function onConfigLoadFailure(_arg_1:IOErrorEvent):void
        {
            var _local_2:Object = {"message":_arg_1.text};
            var _local_3:SFSEvent = new SFSEvent(SFSEvent.onConfigLoadFailure, _local_2);
            dispatchEvent(_local_3);
        }

        private function setupMessageHandlers():void
        {
            this.sysHandler = new SysHandler(this);
            this.extHandler = new ExtHandler(this);
            this.addMessageHandler("sys", this.sysHandler);
            this.addMessageHandler("xt", this.extHandler);
        }

        private function addMessageHandler(_arg_1:String, _arg_2:IMessageHandler):void
        {
            if (this.messageHandlers[_arg_1] == null)
            {
                this.messageHandlers[_arg_1] = _arg_2;
            }
            else
            {
                this.debugMessage((("Warning, message handler called: " + _arg_1) + " already exist!"));
            };
        }

        private function debugMessage(_arg_1:String):void
        {
            var _local_2:SFSEvent;
            if (this.debug)
            {
                trace(("[Net] " + _arg_1));
                _local_2 = new SFSEvent(SFSEvent.onDebugMessage, {"message":_arg_1});
                dispatchEvent(_local_2);
            };
        }

        private function send(_arg_1:Object, _arg_2:String, _arg_3:Number, _arg_4:String):void
        {
            var _local_5:String = this.makeXmlHeader(_arg_1);
            _local_5 = (_local_5 + ((((((("<body action='" + _arg_2) + "' r='") + _arg_3) + "'>") + _arg_4) + "</body>") + this.closeHeader()));
            if (this.debug)
            {
                this.debugMessage((("[Sending]: " + _local_5) + "\n"));
            };
            if (this.isHttpMode)
            {
                this.httpConnection.send(_local_5);
            }
            else
            {
                this.writeToSocket(_local_5);
            };
        }

        private function writeToSocket(_arg_1:String):void
        {
            var _local_2:ByteArray = new ByteArray();
            _local_2.writeUTFBytes(_arg_1);
            _local_2.writeByte(0);
            if (this.rsTok != null)
            {
                this.rsTx++;
                this.rsOut.push(_local_2);
                this.rsOutBytes = (this.rsOutBytes + _local_2.length);
                if (this.rsOutBytes > RS_OUT_CAP)
                {
                    if (this.rsState != RS_LIVE)
                    {
                        setTimeout(this.rsOverflow, 0);
                        return;
                    };
                    this.rsSend("~o");
                    this.rsReset();
                }
                else
                {
                    if (this.rsState != RS_LIVE)
                    {
                        return;
                    };
                    try
                    {
                        this.socketConnection.writeBytes(_local_2);
                        this.socketConnection.flush();
                    }
                    catch(err:Error)
                    {
                    };
                    return;
                };
            };
            this.socketConnection.writeBytes(_local_2);
            this.socketConnection.flush();
        }

        private function writeToSocketLinux(_arg_1:String):void
        {
            var _local_2:int;
            while (_local_2 < _arg_1.length)
            {
                this.socketConnection.writeByte(_arg_1.charCodeAt(_local_2));
                _local_2++;
            };
            this.socketConnection.writeByte(0);
            this.socketConnection.flush();
        }

        private function makeXmlHeader(_arg_1:Object):String
        {
            var _local_3:String;
            var _local_2:* = "<msg";
            for (_local_3 in _arg_1)
            {
                _local_2 = (_local_2 + ((((" " + _local_3) + "='") + _arg_1[_local_3]) + "'"));
            };
            return (_local_2 + ">");
        }

        private function closeHeader():String
        {
            return ("</msg>");
        }

        private function checkBuddyDuplicates(_arg_1:String):Boolean
        {
            var _local_3:Object;
            var _local_2:Boolean;
            for each (_local_3 in this.buddyList)
            {
                if (_local_3.name == _arg_1)
                {
                    _local_2 = true;
                    break;
                };
            };
            return (_local_2);
        }

        private function xmlReceived(_arg_1:String):void
        {
            var _local_2:XML = new XML(_arg_1);
            var _local_3:String = _local_2.@t;
            var _local_4:String = _local_2.body.@action;
            var _local_5:int = int(_local_2.body.@r);
            var _local_6:IMessageHandler = this.messageHandlers[_local_3];
            if (_local_6 != null)
            {
                _local_6.handleMessage(_local_2, XTMSG_TYPE_XML);
            };
        }

        private function jsonReceived(_arg_1:String):void
        {
            var _local_2:Object = JSON.parse(_arg_1);
            var _local_3:String = _local_2["t"];
            var _local_4:IMessageHandler = this.messageHandlers[_local_3];
            if (_local_4 != null)
            {
                _local_4.handleMessage(_local_2["b"], XTMSG_TYPE_JSON);
            };
        }

        private function strReceived(_arg_1:String):void
        {
            var _local_2:Array = _arg_1.substr(1, (_arg_1.length - 2)).split(MSG_STR);
            var _local_3:String = _local_2[0];
            var _local_4:IMessageHandler = this.messageHandlers[_local_3];
            if (_local_4 != null)
            {
                _local_4.handleMessage(_local_2.splice(1, (_local_2.length - 1)), XTMSG_TYPE_STR);
            };
        }

        private function getXmlRoomVariable(_arg_1:Object):String
        {
            var _local_2:String = _arg_1.name.toString();
            var _local_3:* = _arg_1.val;
            var _local_4:String = ((_arg_1.priv) ? "1" : "0");
            var _local_5:String = ((_arg_1.persistent) ? "1" : "0");
            var _local_6:String;
            var _local_7:* = typeof(_local_3);
            if (_local_7 == "boolean")
            {
                _local_6 = "b";
                _local_3 = ((_local_3) ? "1" : "0");
            }
            else
            {
                if (_local_7 == "number")
                {
                    _local_6 = "n";
                }
                else
                {
                    if (_local_7 == "string")
                    {
                        _local_6 = "s";
                    }
                    else
                    {
                        if ((((_local_3 == null) && (_local_7 == "object")) || (_local_7 == "undefined")))
                        {
                            _local_6 = "x";
                            _local_3 = "";
                        };
                    };
                };
            };
            if (_local_6 != null)
            {
                return (((((((((("<var n='" + _local_2) + "' t='") + _local_6) + "' pr='") + _local_4) + "' pe='") + _local_5) + "'><![CDATA[") + _local_3) + "]]></var>");
            };
            return ("");
        }

        private function getXmlUserVariable(_arg_1:Object):String
        {
            var _local_3:*;
            var _local_4:String;
            var _local_5:String;
            var _local_6:String;
            var _local_2:* = "<vars>";
            for (_local_6 in _arg_1)
            {
                _local_3 = _arg_1[_local_6];
                _local_5 = typeof(_local_3);
                _local_4 = null;
                if (_local_5 == "boolean")
                {
                    _local_4 = "b";
                    _local_3 = ((_local_3) ? "1" : "0");
                }
                else
                {
                    if (_local_5 == "number")
                    {
                        _local_4 = "n";
                    }
                    else
                    {
                        if (_local_5 == "string")
                        {
                            _local_4 = "s";
                        }
                        else
                        {
                            if ((((_local_3 == null) && (_local_5 == "object")) || (_local_5 == "undefined")))
                            {
                                _local_4 = "x";
                                _local_3 = "";
                            };
                        };
                    };
                };
                if (_local_4 != null)
                {
                    _local_2 = (_local_2 + (((((("<var n='" + _local_6) + "' t='") + _local_4) + "'><![CDATA[") + _local_3) + "]]></var>"));
                };
            };
            return (_local_2 + "</vars>");
        }

        private function checkRoomList():Boolean
        {
            return (true);
        }

        private function checkJoin():Boolean
        {
            var _local_1:Boolean = true;
            if (this.activeRoomId < 0)
            {
                _local_1 = false;
                this.errortrace("You haven't joined any rooms!\nIn order to interact with the server you should join at least one room.\nPlease consult the documentation for more infos.");
            };
            return (_local_1);
        }

        private function errortrace(_arg_1:String):void
        {
            trace(("[Net] ERR " + _arg_1));
        }

        private function handleHttpConnect(_arg_1:HttpEvent):void
        {
            this.handleSocketConnection(null);
            this.connected = true;
            this.httpConnection.send(HTTP_POLL_REQUEST);
        }

        private function handleHttpClose(_arg_1:HttpEvent):void
        {
            this.initialize();
            var _local_2:SFSEvent = new SFSEvent(SFSEvent.onConnectionLost, {});
            dispatchEvent(_local_2);
        }

        private function handleHttpData(_arg_1:HttpEvent):void
        {
            var _local_4:String;
            var _local_5:int;
            var _local_2:String = (_arg_1.params.data as String);
            var _local_3:Array = _local_2.split("\n");
            if (_local_3[0] != "")
            {
                _local_5 = 0;
                while (_local_5 < (_local_3.length - 1))
                {
                    _local_4 = _local_3[_local_5];
                    if (_local_4.length > 0)
                    {
                        this.handleMessage(_local_4);
                    };
                    _local_5++;
                };
                if (this._httpPollSpeed > 0)
                {
                    setTimeout(this.handleDelayedPoll, this._httpPollSpeed);
                }
                else
                {
                    this.handleDelayedPoll();
                };
            };
        }

        private function handleDelayedPoll():void
        {
            this.httpConnection.send(HTTP_POLL_REQUEST);
        }

        private function handleHttpError(_arg_1:HttpEvent):void
        {
            trace("[Net] ERR handleHttpError");
            if (!this.connected)
            {
                this.dispatchConnectionError();
            };
        }

        private function handleSocketConnection(_arg_1:Event):void
        {
            if (this.rsState == RS_DIAL)
            {
                this.rsState = RS_WAIT;
                this.rsSend(((((((("~r" + this.rsTok) + ",") + this.rsRx) + ",") + this.rsTx) + ",") + this.rsGen));
                return;
            };
            var _local_2:Object = {"t":"sys"};
            var _local_3:* = (((((("<ver v='" + this.majVersion.toString()) + this.minVersion.toString()) + this.subVersion.toString()) + "'") + ((this.isHttpMode) ? "" : " rs='1'")) + " />");
            this.send(_local_2, "verChk", 0, _local_3);
        }

        public function get resuming():Boolean
        {
            return ((!(this.rsTok == null)) && (!(this.rsState == RS_LIVE)));
        }

        public function get resumedAt():int
        {
            return (this.rsUpAt);
        }

        public function get sentCount():int
        {
            return (this.rsTx);
        }

        public function taken(_arg_1:int):Boolean
        {
            return ((this.rsTok == null) || (this.rsAcked >= _arg_1));
        }

        private function rsSend(_arg_1:String):void
        {
            var _local_2:ByteArray = new ByteArray();
            _local_2.writeUTFBytes(_arg_1);
            _local_2.writeByte(0);
            try
            {
                this.socketConnection.writeBytes(_local_2);
                this.socketConnection.flush();
            }
            catch(err:Error)
            {
            };
        }

        private function rsReset():void
        {
            this.rsTok = null;
            this.rsState = RS_LIVE;
            this.rsEnded = false;
            this.rsStall = false;
            this.rsOut = [];
            this.rsOutBytes = 0;
            clearTimeout(this.rsWaitId);
            if (this.rsTimer != null)
            {
                this.rsTimer.stop();
            };
        }

        private function rsHello(_arg_1:String):void
        {
            var _local_2:Array = _arg_1.split(",");
            var _local_3:int = int(_local_2[1]);
            if (((((!(this.rsTok == null)) || (this.isHttpMode)) || (String(_local_2[0]).length < 16)) || (_local_3 <= 0)))
            {
                return;
            };
            this.rsTok = _local_2[0];
            this.rsGrace = Math.min(_local_3, 120000);
            this.rsRx = (this.rsTx = (this.rsAcked = (this.rsTold = (this.rsGen = 0))));
            this.rsOut = [];
            this.rsOutBytes = 0;
            this.rsEnded = false;
            this.rsState = RS_LIVE;
            this.rsPinged = false;
            this.rsLastRecv = (this.rsLastTick = getTimer());
            if (this.rsTimer == null)
            {
                this.rsTimer = new Timer(1000);
                this.rsTimer.addEventListener(TimerEvent.TIMER, this.rsTick);
            };
            this.rsTimer.reset();
            this.rsTimer.start();
        }

        private function rsTrim(_arg_1:int):void
        {
            var _local_2:int = (_arg_1 - this.rsAcked);
            var _local_3:int;
            while (_local_3 < _local_2)
            {
                this.rsOutBytes = (this.rsOutBytes - ByteArray(this.rsOut[_local_3]).length);
                _local_3++;
            };
            this.rsOut.splice(0, _local_2);
            this.rsAcked = _arg_1;
        }

        private function rsControl(_arg_1:String):void
        {
            var _local_4:int;
            var _local_2:String = _arg_1.charAt(1);
            var _local_3:String = _arg_1.substr(2);
            if (_local_2 == "h")
            {
                this.rsHello(_local_3);
            }
            else
            {
                if (this.rsTok == null)
                {
                    return;
                };
                if (_local_2 == "a")
                {
                    _local_4 = int(_local_3);
                    if (((_local_4 >= this.rsAcked) && (_local_4 <= this.rsTx)))
                    {
                        this.rsTrim(_local_4);
                    };
                }
                else
                {
                    if (_local_2 == "R")
                    {
                        if (this.rsState == RS_WAIT)
                        {
                            this.rsResumed(int(_local_3));
                        };
                    }
                    else
                    {
                        if (_local_2 == "e")
                        {
                            this.rsEnded = true;
                        }
                        else
                        {
                            if (_local_2 == "x")
                            {
                                this.rsEnd("refused");
                            };
                        };
                    };
                };
            };
        }

        private function rsResumed(_arg_1:int):void
        {
            var _local_2:ByteArray;
            if (((_arg_1 < this.rsAcked) || (_arg_1 > this.rsTx)))
            {
                this.rsSend("~b");
                this.rsEnd("refused");
                return;
            };
            this.rsTrim(_arg_1);
            this.rsState = RS_LIVE;
            this.rsPinged = false;
            this.rsTold = -1;
            this.rsLastRecv = (this.rsUpAt = getTimer());
            this.rsSend(("~s" + _arg_1));
            try
            {
                for each (_local_2 in this.rsOut)
                {
                    this.socketConnection.writeBytes(_local_2);
                    this.socketConnection.flush();
                };
            }
            catch(err:Error)
            {
            };
            trace((((("[Net] resumed (try " + (this.rsTry + 1)) + ", resent ") + this.rsOut.length) + ")"));
            this.rsSignal(true);
        }

        private function rsTick(_arg_1:TimerEvent):void
        {
            var _local_3:int;
            if (this.rsTok == null)
            {
                return;
            };
            var _local_2:int = getTimer();
            if ((((_local_2 - this.rsLastTick) > 3000) && ((_local_2 - this.rsLastRecv) > 4000)))
            {
                this.rsLastRecv = (_local_2 - 4000);
                this.rsPinged = false;
            };
            this.rsLastTick = _local_2;
            if (this.rsState == RS_LIVE)
            {
                if (((this.socketConnection.connected) && (this.socketConnection.bytesAvailable > 0)))
                {
                    this.rsLastRecv = _local_2;
                };
                _local_3 = (_local_2 - this.rsLastRecv);
                if (_local_3 >= 8000)
                {
                    this.rsDrop("silent");
                    return;
                };
                if (((!(this.rsRx == this.rsTold)) || (this.rsOut.length > 0)))
                {
                    this.rsTold = this.rsRx;
                    this.rsSend(("~a" + this.rsRx));
                };
                if (((_local_3 >= 4000) && (!(this.rsPinged))))
                {
                    this.rsPinged = true;
                    this.rsSend("~p");
                }
                else
                {
                    if ((((_local_3 >= 5000) && (this.rsPinged)) && (!(this.rsStall))))
                    {
                        this.rsStall = true;
                        this.rsSignal(false);
                    };
                };
            }
            else
            {
                if (this.rsState == RS_GAP)
                {
                    if (_local_2 >= (this.rsDeadline + 1000))
                    {
                        this.rsEnd("timeout");
                    };
                }
                else
                {
                    if ((((_local_2 - this.rsTryStart) >= RS_TRY_MAX) || (_local_2 >= this.rsDeadline)))
                    {
                        this.rsTryFailed();
                    };
                };
            };
        }

        private function rsKill():void
        {
            this.cleanupSocketListeners();
            try
            {
                this.socketConnection.close();
            }
            catch(err:Error)
            {
            };
            this.byteBuffer.length = 0;
            this.discGen++;
        }

        private function rsDrop(_arg_1:String):void
        {
            trace((("[Net] link lost (" + _arg_1) + "), resuming"));
            this.rsStall = false;
            this.rsKill();
            if (this.rsEnded)
            {
                this.rsEnd("ended");
                return;
            };
            this.rsState = RS_GAP;
            this.rsDeadline = (getTimer() + this.rsGrace);
            this.rsTry = 0;
            this.rsDial();
            if (((this.rsTok == null) || (this.rsState == RS_LIVE)))
            {
                return;
            };
            this.rsSignal(false);
        }

        private function rsSignal(_arg_1:Boolean):void
        {
            try
            {
                dispatchEvent(new SFSEvent(SFSEvent.onConnectionResume, {"up":_arg_1}));
            }
            catch(err:Error)
            {
            };
        }

        private function rsDial():void
        {
            var now:int = getTimer();
            if (now >= this.rsDeadline)
            {
                this.rsEnd("timeout");
                return;
            };
            this.rsGen++;
            this.rsTryStart = now;
            this.rsState = RS_DIAL;
            this.socketConnection = new Socket();
            this.socketConnection.timeout = Math.max(250, Math.min(RS_TRY_MAX, (this.rsDeadline - now)));
            this.setupSocketListeners();
            try
            {
                this.socketConnection.connect(this.ipAddress, this.port);
            }
            catch(err:Error)
            {
                rsTryFailed();
            };
        }

        private function rsTryFailed():void
        {
            if (((!(this.rsState == RS_DIAL)) && (!(this.rsState == RS_WAIT))))
            {
                return;
            };
            var _local_1:int = RS_DELAYS[Math.min(this.rsTry, (RS_DELAYS.length - 1))];
            this.rsTry++;
            var _local_2:int = Math.max(0, ((this.rsTryStart + _local_1) - getTimer()));
            if ((getTimer() + _local_2) >= this.rsDeadline)
            {
                if (this.rsState == RS_WAIT)
                {
                    this.rsSend("~b");
                };
                this.rsEnd("timeout");
                return;
            };
            this.rsKill();
            this.rsState = RS_GAP;
            clearTimeout(this.rsWaitId);
            this.rsWaitId = setTimeout(this.rsDial, _local_2);
        }

        private function rsOverflow():void
        {
            if (this.rsState != RS_LIVE)
            {
                this.rsEnd("overflow");
            };
        }

        private function rsEnd(_arg_1:String):void
        {
            if (this.rsTok == null)
            {
                return;
            };
            trace((("[Net] resume ended (" + _arg_1) + ")"));
            this.rsReset();
            this.rsKill();
            this.initialize();
            dispatchEvent(new SFSEvent(SFSEvent.onConnectionLost, {
                "disconnect":true,
                "resume":_arg_1
            }));
        }

        private function handleSocketDisconnection(_arg_1:Event):void
        {
            if (this.rsTok != null)
            {
                if (((this.rsState == RS_DIAL) || (this.rsState == RS_WAIT)))
                {
                    this.rsTryFailed();
                    return;
                };
                if (((this.rsState == RS_LIVE) && (!(this.rsEnded))))
                {
                    this.rsDrop("closed");
                    return;
                };
                this.rsReset();
            };
            this.cleanupSocketListeners();
            this.initialize();
            var _local_2:SFSEvent = new SFSEvent(SFSEvent.onConnectionLost, {"disconnect":true});
            dispatchEvent(_local_2);
        }

        private function handleIOError(_arg_1:IOErrorEvent):void
        {
            if (((this.rsState == RS_DIAL) || (this.rsState == RS_WAIT)))
            {
                this.rsTryFailed();
                return;
            };
            this.tryBlueBoxConnection(_arg_1);
        }

        private function tryBlueBoxConnection(_arg_1:ErrorEvent):void
        {
            var _local_2:String;
            var _local_3:int;
            if (!this.connected)
            {
                if (this.smartConnect)
                {
                    this.debugMessage("Socket connection failed. Trying BlueBox");
                    this.isHttpMode = true;
                    _local_2 = ((this.blueBoxIpAddress != null) ? this.blueBoxIpAddress : this.ipAddress);
                    _local_3 = ((this.blueBoxPort != 0) ? this.blueBoxPort : this.httpPort);
                    this.httpConnection.connect(_local_2, _local_3);
                }
                else
                {
                    this.dispatchConnectionError();
                };
            }
            else
            {
                dispatchEvent(_arg_1);
                this.debugMessage(("[WARN] Connection error: " + _arg_1.text));
            };
        }

        private function handleSocketError(_arg_1:SecurityErrorEvent):void
        {
            this.debugMessage(("Socket Error: " + _arg_1.text));
        }

        private function handleSecurityError(_arg_1:SecurityErrorEvent):void
        {
            if (((this.rsState == RS_DIAL) || (this.rsState == RS_WAIT)))
            {
                this.rsTryFailed();
                return;
            };
            this.tryBlueBoxConnection(_arg_1);
        }

        private function handleSocketData(evt:Event):void
        {
            var msgStr:String;
            var bytes:int = this.socketConnection.bytesAvailable;
            if (bytes <= 0)
            {
                return;
            };
            var gen:int = this.discGen;
            this.rsLastRecv = getTimer();
            this.rsPinged = false;
            if (this.rsStall)
            {
                this.rsStall = false;
                if (((!(this.rsTok == null)) && (this.rsState == RS_LIVE)))
                {
                    this.rsSignal(true);
                };
            };
            var chunk:ByteArray = this.socketChunk;
            chunk.length = 0;
            this.socketConnection.readBytes(chunk, 0, bytes);
            var start:int;
            var i:int;
            while (i < bytes)
            {
                if (chunk[i] == 0)
                {
                    if (this.byteBuffer.length > 0)
                    {
                        if (i > start)
                        {
                            this.byteBuffer.writeBytes(chunk, start, (i - start));
                        };
                        this.byteBuffer.position = 0;
                        msgStr = this.byteBuffer.readUTFBytes(this.byteBuffer.length);
                        this.byteBuffer.length = 0;
                    }
                    else
                    {
                        chunk.position = start;
                        msgStr = chunk.readUTFBytes((i - start));
                    };
                    start = (i + 1);
                    if (msgStr.charCodeAt(0) == 126)
                    {
                        this.rsControl(msgStr);
                        if (gen != this.discGen)
                        {
                            this.byteBuffer.length = 0;
                            chunk.length = 0;
                            return;
                        };
                    }
                    else
                    {
                        if (this.rsTok != null)
                        {
                            if (this.rsState != RS_LIVE)
                            {
                                this.rsSend("~b");
                                this.rsEnd("refused");
                                return;
                            };
                            this.rsRx++;
                        };
                        try
                        {
                            this.handleMessage(msgStr);
                        }
                        catch(err:Error)
                        {
                            if (!debug)
                            {
                                trace(("[Net] handleMessage error: " + err.message));
                            };
                            debugMessage(("handleMessage error: " + err.message));
                        };
                        if (gen != this.discGen)
                        {
                            this.byteBuffer.length = 0;
                            chunk.length = 0;
                            return;
                        };
                    };
                };
                i = (i + 1);
            };
            if (start < bytes)
            {
                this.byteBuffer.writeBytes(chunk, start, (bytes - start));
            };
            chunk.length = 0;
        }

        private function handleMessage(_arg_1:String):void
        {
            if (_arg_1.charCodeAt(0) == 90)
            {
                _arg_1 = unpack(_arg_1);
            };
            if (((this.debug) && (!(_arg_1 == "ok"))))
            {
                this.debugMessage((((("[ RECEIVED ]: " + _arg_1) + ", (len: ") + _arg_1.length) + ")"));
            };
            var _local_2:String = _arg_1.charAt(0);
            if (_local_2 == MSG_XML)
            {
                this.xmlReceived(_arg_1);
            }
            else
            {
                if (_local_2 == MSG_STR)
                {
                    this.strReceived(_arg_1);
                }
                else
                {
                    if (_local_2 == MSG_JSON)
                    {
                        this.jsonReceived(_arg_1);
                    };
                };
            };
        }

        private function dispatchConnectionError():void
        {
            var _local_1:Object = {};
            _local_1.success = false;
            _local_1.error = "I/O Error";
            var _local_2:SFSEvent = new SFSEvent(SFSEvent.onConnection, _local_1);
            dispatchEvent(_local_2);
        }


    }
}//package it.gotoandplay.smartfoxserver

