// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//ChatBase

package 
{
    import flash.net.SharedObject;
    import flash.utils.Timer;
    import flash.events.Event;
    import flash.display.MovieClip;
    import flash.filters.BevelFilter;
    import flash.events.MouseEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import flash.net.*;
    import flash.utils.*;
    import flash.filters.*;

    public class ChatBase 
    {

        public var rootClass:*;
        public var chn:Object = new Object();
        public var myMsgs:Array = [];
        public var myMsgsI:int = 0;
        public var pmSourceA:Array = [];
        public var pmI:int = 0;
        public var pmNm:String = "";
        protected var pmMode:int = 0;
        public var ignoreList:SharedObject = SharedObject.getLocal("ignoreList", "/");
        public var mute:Object = {
            "ts":0,
            "cd":0,
            "timer":new Timer(0, 1)
        };
        public var legalChars:String = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789~!@#$%^&*_+-=:\"?,./;'\\|<>() ";
        public var legalCharsStrict:String = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
        public var markChars:String = "~!@#$%^&*()_+-=:\"<>?,.;'\\";
        public var strictComparisonChars:String = "~!@#$%^&*()_+-=:\"<>?,.;'\\ÇüéâäåçêëèïîìÄÅæÆôöòûùÿ֣¥áíóúñ?£ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖØÙÚÛÜÝß";
        public var strictComparisonCharsB:String = "~!#%^&()_+-=:\"<>?,.;'\\ÇüéâäåçêëèïîìÄÅæÆôöòûùÿ֣¥áíóúñ?£ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖØÙÚÛÜÝß";
        public var illegalStrings:Array = ["&#", "www", "http", "https", "ftp", ".com", ".c0m", ".net", ".org", ".de", ".ru", ".sg", ".ph", ".tk", "dotcom", "freegold", "freecoins", "freeadventurecoins", "freelevels", "freeitems", "freeupgrades", "gmail", "yahoo", "hotmail", "aol", "formfacil", "email", "password"];
        public var modWhisperCheckList:Array = ["trade", "free", "acs", "member", "pass", "login", "user", "imamod", "iamamod", "i'mamod", "account"];
        public var unsendable:Array = ["@"];
        public var emailWarning:String = "WARNING: Never give your email or password to anyone else. Moderators have gold names. If a player does not have a gold name they are NOT a moderator or staff member.";
        public var regExpA:RegExp = /(a{2,})/gi;
        public var regExpE:RegExp = /(e{2,})/gi;
        public var regExpI:RegExp = /(i{2,})/gi;
        public var regExpO:RegExp = /(o{2,})/gi;
        public var regExpU:RegExp = /(u{2,})/gi;
        public var regExpSPACE:RegExp = /(\s{2,})/gi;
        protected var regExpMod:RegExp = /(\(|<)mod(era(t|d)or)?(>|\))/gi;
        public var regExpURL:RegExp = new RegExp("\\bhttps://[-A-Za-z0-9+&@#/%?=~_|!:,.;]*[-A-Za-z0-9+&@#/%=~_|]", "gi");
        public var t:Timer = new Timer(500, 1);
        public var windowTimer:Timer = new Timer(60000, 1);

        public function ChatBase()
        {
            this.initChannels();
        }

        protected function initChannels():void
        {
            this.chn.cur = {};
            this.chn.lastPublic = {};
            this.chn.xt = "zm";
            this.chn.zone = {};
            this.chn.trade = {};
            this.chn.moderator = {};
            this.chn.warning = {};
            this.chn.server = {};
            this.chn.event = {};
            this.chn.whisper = {};
            this.chn.party = {};
            this.chn.guild = {};
            this.chn.wheel = {};
            this.chn.zone.col = 10275581;
            this.chn.trade.col = 13827476;
            this.chn.moderator.col = 16763955;
            this.chn.warning.col = 0xA80000;
            this.chn.server.col = 0xFFFF;
            this.chn.event.col = 0xFF00;
            this.chn.whisper.col = 0xFF00FF;
            this.chn.party.col = 52479;
            this.chn.guild.col = 0x99FF00;
            this.chn.wheel.col = 16763955;
            this.chn.zone.colStr = "9CCAFD";
            this.chn.trade.colStr = "D2FD94";
            this.chn.moderator.colStr = "FFCC33";
            this.chn.warning.colStr = "A80000";
            this.chn.server.colStr = "00FFFF";
            this.chn.event.colStr = "00FF00";
            this.chn.whisper.colStr = "FF00FF";
            this.chn.party.colStr = "00CCFF";
            this.chn.guild.colStr = "99FF00";
            this.chn.wheel.colStr = "FFCC33";
            this.chn.zone.str = "zone";
            this.chn.trade.str = "trade";
            this.chn.moderator.str = "moderator";
            this.chn.warning.str = "warning";
            this.chn.server.str = "server";
            this.chn.event.str = "event";
            this.chn.whisper.str = "whisper";
            this.chn.party.str = "party";
            this.chn.guild.str = "guild";
            this.chn.wheel.str = "wheel";
            this.chn.zone.typ = "message";
            this.chn.trade.typ = "message";
            this.chn.moderator.typ = "whisper";
            this.chn.warning.typ = "server";
            this.chn.server.typ = "server";
            this.chn.event.typ = "event";
            this.chn.whisper.typ = "whisper";
            this.chn.party.typ = "message";
            this.chn.guild.typ = "message";
            this.chn.wheel.typ = "whisper";
            this.chn.zone.tag = "";
            this.chn.trade.tag = "";
            this.chn.moderator.tag = "Moderator";
            this.chn.warning.tag = "";
            this.chn.server.tag = "";
            this.chn.whisper.tag = "Whisper";
            this.chn.event.tag = "";
            this.chn.party.tag = "Party";
            this.chn.guild.tag = "Guild";
            this.chn.wheel.tag = "Wheel of Doom";
            this.chn.zone.rid = 0;
            this.chn.trade.rid = 0;
            this.chn.moderator.rid = 0;
            this.chn.warning.rid = 0;
            this.chn.server.rid = 0;
            this.chn.event.rid = 0;
            this.chn.whisper.rid = 0;
            this.chn.party.rid = 32123;
            this.chn.guild.rid = 0;
            this.chn.wheel.rid = 0;
            this.chn.zone.act = 1;
            this.chn.trade.act = 0;
            this.chn.moderator.act = 1;
            this.chn.warning.act = 1;
            this.chn.server.act = 1;
            this.chn.event.act = 1;
            this.chn.whisper.act = 1;
            this.chn.party.act = 0;
            this.chn.guild.act = 0;
            this.chn.wheel.act = 1;
            this.chn.cur = this.chn.zone;
            this.chn.lastPublic = this.chn.cur;
            if (this.ignoreList.data.users == undefined)
            {
                this.ignoreList.data.users = [];
            };
        }

        public function isIgnored(_arg_1:String):Boolean
        {
            if (this.ignoreList.data.users == null)
            {
                return (false);
            };
            var _local_2:String = _arg_1.toLowerCase();
            var _local_3:int;
            while (_local_3 < this.ignoreList.data.users.length)
            {
                if (this.ignoreList.data.users[_local_3].toLowerCase() == _local_2)
                {
                    return (true);
                };
                _local_3++;
            };
            return (false);
        }

        public function addIgnore(username:String):Boolean
        {
            if (this.isIgnored(username))
            {
                return (false);
            };
            this.ignoreList.data.users.push(username);
            try
            {
                this.ignoreList.flush();
            }
            catch(e:Error)
            {
                trace(("[Chat] ERR addIgnore: ignoreList flush: " + e.message));
            };
            return (true);
        }

        public function removeIgnore(username:String):Boolean
        {
            var lowerName:String = username.toLowerCase();
            var i:int;
            while (i < this.ignoreList.data.users.length)
            {
                if (this.ignoreList.data.users[i].toLowerCase() == lowerName)
                {
                    this.ignoreList.data.users.splice(i, 1);
                    try
                    {
                        this.ignoreList.flush();
                    }
                    catch(e:Error)
                    {
                        trace(("[Chat] ERR removeIgnore: ignoreList flush: " + e.message));
                    };
                    return (true);
                };
                i = (i + 1);
            };
            return (false);
        }

        public function hasIllegalString(_arg_1:String):Boolean
        {
            var _local_2:String = _arg_1.toLowerCase();
            var _local_3:int;
            while (_local_3 < this.illegalStrings.length)
            {
                if (_local_2.indexOf(this.illegalStrings[_local_3]) > -1)
                {
                    return (true);
                };
                _local_3++;
            };
            return (false);
        }

        public function hasModImpersonation(_arg_1:String):Boolean
        {
            var _local_2:String = _arg_1.toLowerCase();
            var _local_3:int;
            while (_local_3 < this.modWhisperCheckList.length)
            {
                if (_local_2.indexOf(this.modWhisperCheckList[_local_3]) > -1)
                {
                    return (true);
                };
                _local_3++;
            };
            return (false);
        }

        public function validateChars(_arg_1:String, _arg_2:Boolean=false):String
        {
            var _local_6:String;
            var _local_3:String = ((_arg_2) ? this.legalCharsStrict : this.legalChars);
            var _local_4:* = "";
            var _local_5:int;
            while (_local_5 < _arg_1.length)
            {
                _local_6 = _arg_1.charAt(_local_5);
                if (_local_3.indexOf(_local_6) > -1)
                {
                    _local_4 = (_local_4 + _local_6);
                };
                _local_5++;
            };
            return (_local_4);
        }

        public function unmuteMe(_arg_1:Event=null):void
        {
        }

        public function getChannelByStr(_arg_1:String):Object
        {
            switch (_arg_1.toLowerCase())
            {
                case "zone":
                    return (this.chn.zone);
                case "trade":
                    return (this.chn.trade);
                case "moderator":
                    return (this.chn.moderator);
                case "warning":
                    return (this.chn.warning);
                case "server":
                    return (this.chn.server);
                case "event":
                    return (this.chn.event);
                case "whisper":
                    return (this.chn.whisper);
                case "party":
                    return (this.chn.party);
                case "guild":
                    return (this.chn.guild);
                case "wheel":
                    return (this.chn.wheel);
                default:
                    return (this.chn.zone);
            };
        }

        protected function initCannedChat(_arg_1:XMLList):MovieClip
        {
            var _local_7:MovieClip;
            var _local_8:MovieClip;
            var _local_9:int;
            var _local_10:MovieClip;
            var _local_11:MovieClip;
            var _local_12:int;
            var _local_13:MovieClip;
            var _local_14:MovieClip;
            var _local_2:MovieClip = new MovieClip();
            var _local_3:Number = 0;
            var _local_4:int;
            while (_local_4 < _arg_1.length())
            {
                _local_7 = new CannedOption();
                _local_7.y = (_local_4 * 23);
                _local_7.addEventListener(MouseEvent.ROLL_OVER, this.onCannedRollOver, false, 0, true);
                _local_7.addEventListener(MouseEvent.ROLL_OUT, this.onCannedRollOut, false, 0, true);
                _local_7.txtChat.text = _arg_1[_local_4].@display;
                if (_local_7.txtChat.textWidth > _local_3)
                {
                    _local_3 = _local_7.txtChat.textWidth;
                };
                if (_arg_1[_local_4].children().length() > 0)
                {
                    _local_7.mcMore.visible = true;
                    _local_7.strID = _arg_1[_local_4].@id;
                    _local_7.addEventListener(MouseEvent.CLICK, this.onCannedSubClick, false, 0, true);
                    _local_8 = new MovieClip();
                    _local_9 = 0;
                    while (_local_9 < _arg_1[_local_4].children().length())
                    {
                        _local_10 = new CannedOption();
                        _local_10.y = (_local_9 * 23);
                        _local_10.addEventListener(MouseEvent.ROLL_OVER, this.onCannedRollOver, false, 0, true);
                        _local_10.addEventListener(MouseEvent.ROLL_OUT, this.onCannedRollOut, false, 0, true);
                        _local_10.txtChat.text = _arg_1[_local_4].children()[_local_9].@display;
                        if (_arg_1[_local_4].children()[_local_9].children().length() > 0)
                        {
                            _local_10.mcMore.visible = true;
                            _local_10.strID = _arg_1[_local_4].children()[_local_9].@id;
                            _local_10.addEventListener(MouseEvent.CLICK, this.onCannedSubClick, false, 0, true);
                            _local_11 = new MovieClip();
                            _local_12 = 0;
                            while (_local_12 < _arg_1[_local_4].children()[_local_9].children().length())
                            {
                                _local_13 = new CannedOption();
                                _local_13.y = (_local_12 * 23);
                                _local_13.addEventListener(MouseEvent.ROLL_OVER, this.onCannedRollOver, false, 0, true);
                                _local_13.addEventListener(MouseEvent.ROLL_OUT, this.onCannedRollOut, false, 0, true);
                                _local_13.txtChat.text = _arg_1[_local_4].children()[_local_9].children()[_local_12].@display;
                                _local_13.mcMore.visible = false;
                                _local_13.strMsg = _arg_1[_local_4].children()[_local_9].children()[_local_12].@text;
                                _local_13.strID = _arg_1[_local_4].children()[_local_9].children()[_local_12].@id;
                                _local_11.addChild(_local_13);
                                _local_13.addEventListener(MouseEvent.CLICK, this.onCannedMsgClick, false, 0, true);
                                _local_12++;
                            };
                            _local_10.mcSub = _local_11;
                            _local_10.addChild(_local_11);
                            _local_11.x = _local_10.txtChat.width;
                            _local_11.visible = false;
                        }
                        else
                        {
                            _local_10.mcMore.visible = false;
                            _local_10.strMsg = _arg_1[_local_4].children()[_local_9].@text;
                            _local_10.strID = _arg_1[_local_4].children()[_local_9].@id;
                            _local_10.addEventListener(MouseEvent.CLICK, this.onCannedMsgClick, false, 0, true);
                        };
                        _local_8.addChild(_local_10);
                        _local_9++;
                    };
                    _local_7.mcSub = _local_8;
                    _local_7.addChild(_local_8);
                    _local_8.x = _local_7.txtChat.width;
                    _local_8.visible = false;
                }
                else
                {
                    _local_7.mcMore.visible = false;
                    _local_7.strMsg = _arg_1[_local_4].@text;
                    _local_7.strID = _arg_1[_local_4].@id;
                    _local_7.addEventListener(MouseEvent.CLICK, this.onCannedMsgClick, false, 0, true);
                };
                _local_2.addChild(_local_7);
                _local_4++;
            };
            var _local_5:int;
            while (_local_5 < _local_2.numChildren)
            {
                _local_14 = MovieClip(_local_2.getChildAt(_local_5));
                _local_14.txtChat.width = (_local_3 + 6);
                _local_14.bg.width = (_local_3 + 20);
                _local_5++;
            };
            var _local_6:BevelFilter = new BevelFilter(1, 45, 0, 1, 0, 1, 0, 0, 1, 3);
            _local_2.filters = [_local_6];
            return (_local_2);
        }

        protected function onCannedRollOver(_arg_1:MouseEvent):void
        {
            var _local_2:MovieClip = MovieClip(_arg_1.currentTarget);
            _local_2.bg.transform.colorTransform = new ColorTransform(1, 1, 1, 1, 25, 25, 25, 0);
        }

        protected function onCannedRollOut(_arg_1:MouseEvent):void
        {
            var _local_2:MovieClip = MovieClip(_arg_1.currentTarget);
            _local_2.bg.transform.colorTransform = new ColorTransform();
        }

        protected function onCannedSubClick(_arg_1:MouseEvent):void
        {
        }

        protected function onCannedMsgClick(_arg_1:MouseEvent):void
        {
        }


    }
}//package 

