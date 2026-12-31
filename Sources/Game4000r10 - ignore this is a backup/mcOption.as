// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//mcOption

package 
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.text.TextField;
    import flash.utils.Timer;
    import liteAssets.mobile.TouchScroll;
    import flash.display.Sprite;
    import flash.display.Stage;
    import flash.geom.ColorTransform;
    import flash.events.TimerEvent;
    import flash.events.MouseEvent;
    import liteAssets.listOptionsItem.RowHeader;
    import flash.events.Event;
    import flash.display.Graphics;
    import flash.display.DisplayObject;
    import flash.geom.Matrix;
    import flash.display.Shape;
    import flash.text.TextFormat;
    import flash.events.FocusEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import liteAssets.mobile.*;
    import flash.text.*;
    import flash.net.*;
    import liteAssets.draw.*;
    import flash.media.*;
    import flash.utils.*;
    import liteAssets.listOptionsItem.*;

    public class mcOption extends MovieClip 
    {

        private static const SECTIONS:Array = ["Controls", "Interface", "Chat", "Combat", "Quests", "Drops", "Graphics & Performance", "Developer", "Other"];
        private static const SECTION_OF:Object = {
            "Keybinds":"Controls",
            "Mobile Controls":"Controls",
            "Mobile UI Size":"Controls",
            "Gamepad Controls":"Controls",
            "Quick Actions":"Controls",
            "Hide UI":"Interface",
            "Reset UI Positions":"Interface",
            "Class Actives/Auras UI":"Interface",
            "Visual Skill CDs":"Interface",
            "Display FPS":"Interface",
            "Show Monster Type":"Interface",
            "Travel Menu":"Interface",
            "Battle Analyzer":"Interface",
            "Char Page":"Interface",
            "Character Select Screen":"Interface",
            "Color Sets":"Interface",
            "Comic Sans Font":"Interface",
            "Chat Settings":"Chat",
            "Chat UI":"Chat",
            "Disable Chat Scrolling":"Chat",
            "Auto-Untarget Dead Targets":"Combat",
            "Auto-Untarget Self":"Combat",
            "Battlepets":"Combat",
            "Disable Damage Numbers":"Combat",
            "Disable Damage Strobe":"Combat",
            "Freeze / Lock Monster Position":"Combat",
            "Allow Quest Log Turn-Ins":"Quests",
            "Reaccept Quest After Turn-In":"Quests",
            "Disable Quest Popup":"Quests",
            "Disable Quest Tracker":"Quests",
            "Quest Pinner":"Quests",
            "Quest Progress Notifications":"Quests",
            "Custom Drops UI":"Drops",
            "Draggable Drops":"Drops",
            "Decline All Drops":"Drops",
            "Item Drops Block List":"Drops",
            "Hide Ground Items":"Drops",
            "Max FPS":"Graphics & Performance",
            "Crowd Mode":"Graphics & Performance",
            "Disable Monster Animations":"Graphics & Performance",
            "Disable Self Animations":"Graphics & Performance",
            "Disable Skill Animations":"Graphics & Performance",
            "Disable Weapon Animations":"Graphics & Performance",
            "Disable Aura Animations":"Graphics & Performance",
            "Hide Healing Bubbles":"Graphics & Performance",
            "Smooth Background":"Graphics & Performance",
            "Static Player Art":"Graphics & Performance",
            "Invisible Monsters":"Graphics & Performance",
            "Hide Players":"Graphics & Performance",
            "Hide Player Names":"Graphics & Performance",
            "@ Debugger":"Developer"
        };

        private const arrQuality:Array = new Array("AUTO", "LOW", "MEDIUM", "HIGH");

        public var bg:MovieClip;
        public var bg2:MovieClip;
        public var bgProf:MovieClip;
        public var btnAcc:SimpleButton;
        public var btnAccount:MovieClip;
        public var btnAdvOptions:SimpleButton;
        public var btnAllSound:SimpleButton;
        public var btnCameraTool:SimpleButton;
        public var btnChange:SimpleButton;
        public var btnChat:MovieClip;
        public var btnFBFriends:SimpleButton;
        public var btnFX:SimpleButton;
        public var btnFriend:SimpleButton;
        public var btnFullscreen:SimpleButton;
        public var btnGame:MovieClip;
        public var btnGeneral:MovieClip;
        public var btnGuild:SimpleButton;
        public var btnHelp:SimpleButton;
        public var btnIgnore:SimpleButton;
        public var btnLeftAllCloak:MovieClip;
        public var btnLeftAnim:MovieClip;
        public var btnLeftCloak:MovieClip;
        public var btnLeftDuel:MovieClip;
        public var btnLeftFriend:MovieClip;
        public var btnLeftGoto:MovieClip;
        public var btnLeftGuild:MovieClip;
        public var btnLeftHelm:MovieClip;
        public var btnLeftOtherPet:MovieClip;
        public var btnLeftParty:MovieClip;
        public var btnLeftPet:MovieClip;
        public var btnLeftProf:MovieClip;
        public var btnLeftTool:MovieClip;
        public var btnLeftWhisp:MovieClip;
        public var btnLink:SimpleButton;
        public var btnLogout:SimpleButton;
        public var btnLogoutFB:MovieClip;
        public var btnLore:SimpleButton;
        public var btnMusic:SimpleButton;
        public var btnPlayer:SimpleButton;
        public var btnRightAllCloak:MovieClip;
        public var btnRightAnim:MovieClip;
        public var btnRightCloak:MovieClip;
        public var btnRightDuel:MovieClip;
        public var btnRightFriend:MovieClip;
        public var btnRightGoto:MovieClip;
        public var btnRightGuild:MovieClip;
        public var btnRightHelm:MovieClip;
        public var btnRightOtherPet:MovieClip;
        public var btnRightParty:MovieClip;
        public var btnRightPet:MovieClip;
        public var btnRightProf:MovieClip;
        public var btnRightTool:MovieClip;
        public var btnRightWhisp:MovieClip;
        public var btnScreen:SimpleButton;
        public var btnShare:SimpleButton;
        public var btnShowAdv:SimpleButton;
        public var fbText:TextField;
        public var latencyStatus:MovieClip;
        public var mcServer:MovieClip;
        public var mcVis:MovieClip;
        public var txtAllCloak:TextField;
        public var txtAnim:TextField;
        public var txtBGProf:TextField;
        public var txtCVersion:TextField;
        public var txtCloak:TextField;
        public var txtDuel:TextField;
        public var txtFBLink:TextField;
        public var txtFriend:TextField;
        public var txtFriendsList:TextField;
        public var txtGoto:TextField;
        public var txtGuild:TextField;
        public var txtHelm:TextField;
        public var txtLatency:TextField;
        public var txtOtherPet:TextField;
        public var txtParty:TextField;
        public var txtPet:TextField;
        public var txtProf:TextField;
        public var txtShare:TextField;
        public var txtTool:TextField;
        public var txtWhisp:TextField;
        private var rootClass:MovieClip;
        private var ptrQ:uint = 0;
        private var serverTimer:Timer = new Timer(1000);
        private var strFriend:String = "{app_id:163679093835836, redirect_uri:'www.aq.com/?something=something', title='title 50 max characters', data='requestTrackingID=5125136'}";
        private var strExclude:String = "";
        private var passMC:MovieClip;
        private var ArrowButtons:Object;
        public var optObj:*;
        public var optItem:*;
        public var Len:*;
        public var optionList:*;
        public var hRun:Number;
        public var dRun:Number;
        public var oy:Number;
        public var mDown:Boolean;
        public var mbY:int;
        public var mbD:int;
        public var mhY:int;
        public var pos:int;
        public var i:int;
        private var touch:TouchScroll;
        private var toolTip:ToolTipMC;
        private var toolTipMC:*;
        public var latency:Number;
        internal var sDown:Boolean;
        private var sbTrack:Sprite;
        private var sbThumb:Sprite;
        private var sbTrackH:int = 0;
        private var sbThumbH:int = -1;
        private var sbDragOff:Number = 0;
        private var sbStage:Stage;
        private var searchBox:Sprite;
        private var searchHint:TextField;
        private var searchClear:Sprite;
        private var sbTouch:Boolean = false;

        public function mcOption(_arg_1:MovieClip)
        {
            addFrameScript(0, this.frame1, 9, this.frame10, 17, this.frame18, 25, this.frame26);
            this.rootClass = _arg_1;
        }

        public function Init():void
        {
            this.btnGeneral.gotoAndStop(1);
            this.btnChat.gotoAndStop(1);
            this.btnAccount.gotoAndStop(1);
            this.btnGame.gotoAndStop(1);
            if (this.currentLabel != "General")
            {
                this.gotoAndStop("General");
            };
            this.btnGeneral.addEventListener(MouseEvent.CLICK, this.onClick, false, 0, true);
            this.btnGeneral.gotoAndStop(2);
            this.btnGeneral.buttonMode = true;
            this.btnChat.addEventListener(MouseEvent.CLICK, this.onClick, false, 0, true);
            this.btnChat.buttonMode = true;
            this.btnAccount.addEventListener(MouseEvent.CLICK, this.onClick, false, 0, true);
            this.btnAccount.buttonMode = true;
            this.btnGame.addEventListener(MouseEvent.CLICK, this.onClick, false, 0, true);
            this.btnGame.buttonMode = true;
            this.bg.btnClose.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
            this.btnChange.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
            this.btnLogout.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
            this.setUpFrame("General");
            this.btnShowAdv.visible = false;
            this.btnAdvOptions.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
            this.bg2.visible = this.rootClass.litePreference.data.bVisible;
            this.bg2.bg.btnClose.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
            this.bg2.bg.btnClose.visible = true;
            this.toolTipMC = this.rootClass.ui.ToolTip;
            this.rootClass.initlitePref();
            this.redraw(this.rootClass.litePref);
            this.bg2.SBar.h.addEventListener(MouseEvent.MOUSE_DOWN, this.onScrDown, false, 0, true);
            this.bg2.addEventListener(MouseEvent.MOUSE_UP, this.onScrUp, false, 0, true);
            this.bg2.addEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel, false, 0, true);
            this.optionList.addEventListener(Event.ENTER_FRAME, this.hEF, false, 0, true);
            this.optionList.addEventListener(Event.ENTER_FRAME, this.dEF, false, 0, true);
            this.touch = TouchScroll.attach(this.bg2, this.touchGet, this.touchSet, this.touchMax);
            this.bg2.txtSearch.addEventListener(Event.CHANGE, this.onSearch, false, 0, true);
            this.bg2.txtSearch.text = "";
            this.buildScrollbar();
            this.buildSearch();
            this.serverTimer.addEventListener(TimerEvent.TIMER, this.timerHandler, false, 0, true);
            this.serverTimer.start();
            this.txtCVersion.visible = true;
            this.txtCVersion.text = this.rootClass.cVersion;
            if (int(this.rootClass.world.myAvatar.objData.iAge) < 18)
            {
                this.rootClass.uoPref.bProf = true;
            };
            this.latency = new Date().getTime();
            var _local_1:ColorTransform = new ColorTransform();
            _local_1.color = 0xFF0000;
            this.latencyStatus.transform.colorTransform = _local_1;
            this.rootClass.sfc.sendXtMessage("zm", "hi", [], "str", 1);
        }

        public function fClose():void
        {
            if (this.touch != null)
            {
                this.touch.detach();
                this.touch = null;
            };
            this.endThumbDrag();
            if (this.optionList != null)
            {
                this.optionList.removeEventListener(Event.ENTER_FRAME, this.hEF);
                this.optionList.removeEventListener(Event.ENTER_FRAME, this.dEF);
            };
            this.serverTimer.stop();
            this.serverTimer.removeEventListener(TimerEvent.TIMER, this.timerHandler);
            var _local_1:MovieClip = MovieClip(parent);
            _local_1.removeChild(this);
            if (_local_1.currentLabel != "Init")
            {
                _local_1.gotoAndPlay("Init");
            };
        }

        public function setProfanity(_arg_1:Boolean):void
        {
            this.bgProf.visible = _arg_1;
            this.txtBGProf.visible = _arg_1;
            this.txtProf.visible = _arg_1;
            this.btnLeftProf.visible = _arg_1;
            this.btnRightProf.visible = _arg_1;
        }

        public function InitAccount():void
        {
            this.btnGeneral.gotoAndStop(1);
            this.btnChat.gotoAndStop(1);
            this.btnAccount.gotoAndStop(1);
            this.btnGame.gotoAndStop(1);
            if (this.currentLabel != "Account")
            {
                this.gotoAndPlay("Account");
            };
            this.btnGeneral.addEventListener(MouseEvent.CLICK, this.onClick, false, 0, true);
            this.btnGeneral.buttonMode = true;
            this.btnChat.addEventListener(MouseEvent.CLICK, this.onClick, false, 0, true);
            this.btnChat.buttonMode = true;
            this.btnGame.addEventListener(MouseEvent.CLICK, this.onClick, false, 0, true);
            this.btnGame.buttonMode = true;
            this.btnAccount.addEventListener(MouseEvent.CLICK, this.onClick, false, 0, true);
            this.btnAccount.buttonMode = true;
            this.btnChange.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
            this.btnLogout.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
            this.bg.btnClose.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
            this.btnAccount.gotoAndStop(2);
            this.serverTimer.addEventListener(TimerEvent.TIMER, this.timerHandler, false, 0, true);
            this.serverTimer.start();
        }

        private function timerHandler(_arg_1:TimerEvent):void
        {
            if (stage == null)
            {
                this.serverTimer.stop();
                this.serverTimer.removeEventListener(TimerEvent.TIMER, this.timerHandler);
            }
            else
            {
                if (this.mcServer != null)
                {
                    this.mcServer.txtTime.text = this.rootClass.date_server.toLocaleTimeString();
                };
            };
            if (MovieClip(parent) != null)
            {
                if (MovieClip(parent).currentLabel != "Option")
                {
                    MovieClip(parent).removeChild(this);
                    this.serverTimer.stop();
                    this.serverTimer.removeEventListener(TimerEvent.TIMER, this.timerHandler);
                };
            };
        }

        public function updateLatency():void
        {
            this.txtLatency.text = (String(this.latency) + " ms");
            var _local_1:ColorTransform = new ColorTransform();
            if (Number(this.latency) < 100)
            {
                _local_1.color = 0xFF00;
            }
            else
            {
                if (Number(this.latency) < 200)
                {
                    _local_1.color = 0xFFFF00;
                }
                else
                {
                    _local_1.color = 0xFF0000;
                };
            };
            this.latencyStatus.transform.colorTransform = _local_1;
        }

        private function wireTabs():void
        {
            var _local_4:MovieClip;
            var _local_1:Array = [this.btnGeneral, this.btnGame, this.btnChat, this.btnAccount];
            var _local_2:uint;
            while (_local_2 < _local_1.length)
            {
                _local_4 = MovieClip(_local_1[_local_2]);
                if (_local_4 != null)
                {
                    _local_4.buttonMode = true;
                    if (!_local_4.hasEventListener(MouseEvent.CLICK))
                    {
                        _local_4.addEventListener(MouseEvent.CLICK, this.onClick, false, 0, true);
                    };
                    _local_4.gotoAndStop(1);
                };
                _local_2++;
            };
            var _local_3:MovieClip;
            switch (this.currentLabel)
            {
                case "General":
                    _local_3 = MovieClip(this.btnGeneral);
                    break;
                case "Gameplay":
                    _local_3 = MovieClip(this.btnGame);
                    break;
                case "Social":
                    _local_3 = MovieClip(this.btnChat);
                    break;
                case "Account":
                    _local_3 = MovieClip(this.btnAccount);
                    break;
            };
            if (_local_3 != null)
            {
                _local_3.gotoAndStop(2);
            };
        }

        private function setUpFrame(_arg_1:String):void
        {
            var _local_2:uint;
            this.wireTabs();
            VolumePanel.soundButton(this, this.onArrowClick);
            switch (_arg_1)
            {
                case "General":
                    if (((this.mcVis == null) || (this.mcServer == null))) break;
                    this.rootClass.userPreference.data.bSoundOn = true;
                    this.mcVis.txtQuality.text = this.rootClass.userPreference.data.quality;
                    this.mcServer.txtServer.text = this.rootClass.objServerInfo.sName;
                    if (!this.mcVis.btnLeftQual.hasEventListener(MouseEvent.CLICK))
                    {
                        this.mcVis.btnLeftQual.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.mcVis.btnRightQual.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnScreen.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnFullscreen.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnMusic.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnFX.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnAllSound.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnCameraTool.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnFriend.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnGuild.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnIgnore.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnAdvOptions.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        _local_2 = 0;
                        while (_local_2 < this.arrQuality.length)
                        {
                            if (this.mcVis.txtQuality.text == this.arrQuality[_local_2])
                            {
                                this.ptrQ = _local_2;
                                break;
                            };
                            _local_2++;
                        };
                    };
                    this.setQual();
                    return;
                case "Gameplay":
                    if (this.btnRightTool == null) break;
                    if (!this.btnRightTool.hasEventListener(MouseEvent.CLICK))
                    {
                        this.btnRightTool.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLeftTool.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnRightPet.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLeftPet.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnRightHelm.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLeftHelm.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnRightCloak.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLeftCloak.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLeftAllCloak.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnRightAllCloak.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnRightGoto.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLeftGoto.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLeftOtherPet.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnRightOtherPet.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnRightAnim.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLeftAnim.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                    };
                    this.txtTool.text = ((this.rootClass.uoPref.bTT) ? "On" : "Off");
                    this.txtPet.text = ((this.rootClass.uoPref.bPet) ? "Yes" : "No");
                    this.txtHelm.text = ((this.rootClass.uoPref.bHelm) ? "Yes" : "No");
                    this.txtCloak.text = ((this.rootClass.uoPref.bCloak) ? "Yes" : "No");
                    this.txtGoto.text = ((this.rootClass.uoPref.bGoto) ? "On" : "Off");
                    this.txtAnim.text = ((this.rootClass.world.showAnimations) ? "On" : "Off");
                    this.txtAllCloak.text = ((this.rootClass.world.hideAllCapes) ? "Yes" : "No");
                    this.txtOtherPet.text = ((this.rootClass.world.hideOtherPets) ? "Yes" : "No");
                    return;
                case "Social":
                    if (this.btnRightParty == null) break;
                    this.setProfanity((int(this.rootClass.world.myAvatar.objData.iAge) >= 18));
                    if (!this.btnRightParty.hasEventListener(MouseEvent.CLICK))
                    {
                        this.btnRightParty.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLeftParty.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnRightFriend.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLeftFriend.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnRightDuel.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLeftDuel.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnRightGuild.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLeftGuild.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnRightWhisp.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLeftWhisp.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnRightProf.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLeftProf.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                    };
                    this.txtParty.text = ((this.rootClass.uoPref.bParty) ? "On" : "Off");
                    this.txtFriend.text = ((this.rootClass.uoPref.bFriend) ? "On" : "Off");
                    this.txtDuel.text = ((this.rootClass.uoPref.bDuel) ? "On" : "Off");
                    this.txtGuild.text = ((this.rootClass.uoPref.bGuild) ? "On" : "Off");
                    this.txtWhisp.text = ((this.rootClass.uoPref.bWhisper) ? "On" : "Off");
                    this.txtProf.text = ((this.rootClass.uoPref.bProf) ? "On" : "Off");
                    return;
                case "Account":
                    if (this.btnAcc == null) break;
                    if (!this.btnAcc.hasEventListener(MouseEvent.CLICK))
                    {
                        this.btnAcc.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnHelp.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnPlayer.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        this.btnLore.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        if (((this.rootClass.world.myAvatar.objData.iAge < 13) || ((Game.objLogin.FBID > 0) && (!(FacebookConnect.isLoggedIn)))))
                        {
                            this.btnLink.visible = false;
                            this.txtFBLink.visible = false;
                            this.fbText.visible = false;
                        }
                        else
                        {
                            this.btnLink.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                        };
                        this.btnLink.visible = false;
                        this.txtFBLink.visible = false;
                    };
                    this.checkFBStatus();
                    this.txtFBLink.mouseEnabled = false;
                    this.btnLogoutFB.visible = FacebookConnect.isLoggedIn;
                    this.btnLogoutFB.addEventListener(MouseEvent.CLICK, this.onArrowClick, false, 0, true);
                    this.btnLogoutFB.buttonMode = true;
                    this.btnFBFriends.visible = false;
                    this.txtFriendsList.visible = false;
                    this.btnShare.visible = false;
                    this.txtShare.visible = false;
                    return;
            };
        }

        private function onClick(_arg_1:MouseEvent):void
        {
            this.btnGeneral.gotoAndStop(1);
            this.btnChat.gotoAndStop(1);
            this.btnAccount.gotoAndStop(1);
            this.btnGame.gotoAndStop(1);
            _arg_1.currentTarget.gotoAndStop(2);
            var _local_2:* = "";
            switch (_arg_1.currentTarget.name)
            {
                case "btnGeneral":
                    _local_2 = "General";
                    break;
                case "btnGame":
                    _local_2 = "Gameplay";
                    break;
                case "btnChat":
                    _local_2 = "Social";
                    break;
                case "btnAccount":
                    _local_2 = "Account";
                    break;
            };
            if (_local_2 != "")
            {
                if (this.currentLabel != _local_2)
                {
                    this.gotoAndStop(_local_2);
                };
                this.setUpFrame(_local_2);
            };
        }

        public function musicVolume(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.litePreference.data.dOptions["iSoundMusic"] = Number((_arg_1.iQty / 100));
                this.rootClass.litePreference.flush();
                if (((this.rootClass.world.sController) && (this.rootClass.world.sController.mChannel)))
                {
                    this.rootClass.world.sController.mChannel.soundTransform = new SoundTransform((_arg_1.iQty / 100));
                };
            };
        }

        public function fxVolume(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.litePreference.data.dOptions["iSoundFX"] = Number((_arg_1.iQty / 100));
                this.rootClass.litePreference.flush();
                this.rootClass.mixer.stf = new SoundTransform((_arg_1.iQty / 100));
            };
        }

        public function allVolume(_arg_1:Object):void
        {
            if (_arg_1.accept)
            {
                this.rootClass.litePreference.data.dOptions["iSoundAll"] = Number((_arg_1.iQty / 100));
                this.rootClass.litePreference.flush();
                SoundMixer.soundTransform = new SoundTransform((_arg_1.iQty / 100));
            };
        }

        private function onArrowClick(_arg_1:MouseEvent):void
        {
            this.rootClass.mixer.playSound("Click");
            switch (_arg_1.currentTarget.name)
            {
                case "btnAdvOptions":
                    this.bg2.visible = (!(this.bg2.visible));
                    this.rootClass.litePreference.data.bVisible = this.bg2.visible;
                    return;
                case "btnLeftQual":
                    this.ptrQ = ((--this.ptrQ < 0) ? 3 : this.ptrQ);
                    this.setQual();
                    return;
                case "btnRightQual":
                    this.ptrQ = ((++this.ptrQ > 3) ? 0 : this.ptrQ);
                    this.setQual();
                    return;
                case "btnScreen":
                    this.rootClass.stage.addChild(new worldCamera(this.rootClass));
                    return;
                case "btnFullscreen":
                    this.rootClass.toggleFullScreen();
                    return;
                case "btnMusic":
                case "btnFX":
                case "btnAllSound":
                case "btnSoundSettings":
                    VolumePanel.open(this.rootClass);
                    return;
                case "btnLeftPet":
                case "btnRightPet":
                    this.txtPet.text = ((this.txtPet.text == "Yes") ? "No" : "Yes");
                    if (this.rootClass.uoPref.bPet)
                    {
                        this.rootClass.uoPref.bPet = false;
                        this.rootClass.world.hideAllPets();
                    }
                    else
                    {
                        this.rootClass.uoPref.bPet = true;
                        this.rootClass.world.showAllPets();
                        if (this.rootClass.world.hideOtherPets)
                        {
                            this.rootClass.world.hideAllPets(false);
                        };
                    };
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["uopref", "bPet", String(this.rootClass.uoPref.bPet)], "str", 1);
                    return;
                case "btnLeftOtherPet":
                case "btnRightOtherPet":
                    this.txtOtherPet.text = ((this.txtOtherPet.text == "Yes") ? "No" : "Yes");
                    if (this.rootClass.world.hideOtherPets)
                    {
                        this.rootClass.world.hideOtherPets = false;
                        this.rootClass.world.showAllPets(false);
                    }
                    else
                    {
                        this.rootClass.world.hideOtherPets = true;
                        this.rootClass.world.hideAllPets(false);
                    };
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["uopref", "bOtherPets", String(this.rootClass.world.hideOtherPets)], "str", 1);
                    return;
                case "btnLeftHelm":
                case "btnRightHelm":
                    this.txtHelm.text = ((this.txtHelm.text == "Yes") ? "No" : "Yes");
                    this.rootClass.uoPref.bHelm = (!(this.rootClass.uoPref.bHelm));
                    this.rootClass.world.myAvatar.dataLeaf.showHelm = this.rootClass.uoPref.bHelm;
                    this.rootClass.world.myAvatar.pMC.setHelmVisibility(this.rootClass.uoPref.bHelm);
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["uopref", "bHelm", String(this.rootClass.uoPref.bHelm)], "str", 1);
                    return;
                case "btnLeftCloak":
                case "btnRightCloak":
                    this.txtCloak.text = ((this.txtCloak.text == "Yes") ? "No" : "Yes");
                    this.rootClass.uoPref.bCloak = (!(this.rootClass.uoPref.bCloak));
                    this.rootClass.world.myAvatar.dataLeaf.showCloak = this.rootClass.uoPref.bCloak;
                    this.rootClass.world.myAvatar.pMC.setCloakVisibility(this.rootClass.uoPref.bCloak);
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["uopref", "bCloak", String(this.rootClass.uoPref.bCloak)], "str", 1);
                    return;
                case "btnLeftAllCloak":
                case "btnRightAllCloak":
                    this.txtAllCloak.text = ((this.txtAllCloak.text == "Yes") ? "No" : "Yes");
                    this.rootClass.world.hideAllCapes = (!(this.rootClass.world.hideAllCapes));
                    this.rootClass.world.setAllCloakVisibility();
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["uopref", "bAllCloak", String(this.rootClass.world.hideAllCapes)], "str", 1);
                    return;
                case "btnLeftTool":
                case "btnRightTool":
                    this.txtTool.text = ((this.txtTool.text == "On") ? "Off" : "On");
                    this.rootClass.uoPref.bTT = (!(this.rootClass.uoPref.bTT));
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["uopref", "bTT", String(this.rootClass.uoPref.bTT)], "str", 1);
                    return;
                case "btnLeftGoto":
                case "btnRightGoto":
                    this.txtGoto.text = ((this.txtGoto.text == "On") ? "Off" : "On");
                    this.rootClass.uoPref.bGoto = (!(this.rootClass.uoPref.bGoto));
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["uopref", "bGoto", String(this.rootClass.uoPref.bGoto)], "str", 1);
                    return;
                case "btnLeftParty":
                case "btnRightParty":
                    this.txtParty.text = ((this.txtParty.text == "On") ? "Off" : "On");
                    this.rootClass.uoPref.bParty = (!(this.rootClass.uoPref.bParty));
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["uopref", "bParty", String(this.rootClass.uoPref.bParty)], "str", 1);
                    return;
                case "btnLeftDuel":
                case "btnRightDuel":
                    this.txtDuel.text = ((this.txtDuel.text == "On") ? "Off" : "On");
                    this.rootClass.uoPref.bDuel = (!(this.rootClass.uoPref.bDuel));
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["uopref", "bDuel", String(this.rootClass.uoPref.bDuel)], "str", 1);
                    return;
                case "btnLeftAnim":
                case "btnRightAnim":
                    this.txtAnim.text = ((this.txtAnim.text == "On") ? "Off" : "On");
                    this.rootClass.world.showAnimations = (!(this.rootClass.world.showAnimations));
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["uopref", "bAnim", String(this.rootClass.world.showAnimations)], "str", 1);
                    return;
                case "btnLeftFriend":
                case "btnRightFriend":
                    this.txtFriend.text = ((this.txtFriend.text == "On") ? "Off" : "On");
                    this.rootClass.uoPref.bFriend = (!(this.rootClass.uoPref.bFriend));
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["uopref", "bFriend", String(this.rootClass.uoPref.bFriend)], "str", 1);
                    return;
                case "btnLeftGuild":
                case "btnRightGuild":
                    this.txtGuild.text = ((this.txtGuild.text == "On") ? "Off" : "On");
                    this.rootClass.uoPref.bGuild = (!(this.rootClass.uoPref.bGuild));
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["uopref", "bGuild", String(this.rootClass.uoPref.bGuild)], "str", 1);
                    return;
                case "btnLeftWhisp":
                case "btnRightWhisp":
                    this.txtWhisp.text = ((this.txtWhisp.text == "On") ? "Off" : "On");
                    this.rootClass.uoPref.bWhisper = (!(this.rootClass.uoPref.bWhisper));
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["uopref", "bWhisper", String(this.rootClass.uoPref.bWhisper)], "str", 1);
                    return;
                case "btnLeftProf":
                case "btnRightProf":
                    this.txtProf.text = ((this.txtProf.text == "On") ? "Off" : "On");
                    this.rootClass.uoPref.bProf = (!(this.rootClass.uoPref.bProf));
                    this.rootClass.sfc.sendXtMessage("zm", "cmd", ["uopref", "bProf", String(this.rootClass.uoPref.bProf)], "str", 1);
                    return;
                case "btnFriend":
                    this.rootClass.world.showFriendsList();
                    return;
                case "btnGuild":
                    this.rootClass.world.showGuildList();
                    return;
                case "btnIgnore":
                    this.rootClass.world.showIgnoreList();
                    return;
                case "btnAcc":
                    navigateToURL(new URLRequest("https://account.aq.com/"), "_blank");
                    return;
                case "btnChar":
                    return;
                case "btnHelp":
                    navigateToURL(new URLRequest("https://www.aq.com/help/"), "_blank");
                    return;
                case "btnCameraTool":
                    this.rootClass.cameraToolMC = new cameraTool(this.rootClass);
                    this.rootClass.cameraToolMC.x = -7;
                    this.rootClass.addChild(this.rootClass.cameraToolMC);
                    this.rootClass.world.visible = false;
                    return;
                case "btnLogout":
                    this.rootClass.logout();
                    return;
                case "btnClose":
                    this.rootClass.ui.mcPopup.onClose();
                    this.rootClass.stage.focus = null;
                    return;
                case "btnLore":
                    navigateToURL(new URLRequest("https://www.aq.com/lore"), "_blank");
                    return;
                case "btnChange":
                    this.rootClass.showServerList();
                    return;
                case "btnPlayer":
                    navigateToURL(new URLRequest("https://www.aq.com/info/handbook/"), "_blank");
                    return;
                case "btnLink":
                    if (FacebookConnect.isLoggedIn)
                    {
                        this.passMC = (new mcFBPassword(this.rootClass) as MovieClip);
                        this.passMC.x = 268;
                        this.passMC.y = 30;
                        this.rootClass.ui.addChild(this.passMC);
                    };
                    return;
                case "btnLogoutFB":
                    FacebookConnect.Logout();
                    this.rootClass.logout();
                    return;
            };
        }

        private function setQual():void
        {
            this.mcVis.txtQuality.text = (this.rootClass.userPreference.data.quality = this.arrQuality[this.ptrQ]);
            if (this.rootClass.userPreference.data.quality == "AUTO")
            {
                stage.quality = "HIGH";
            }
            else
            {
                stage.quality = this.rootClass.userPreference.data.quality;
            };
            try
            {
                this.rootClass.userPreference.flush();
            }
            catch(e:Error)
            {
                trace(("[Game] ERR userPreference flush: " + e.message));
            };
        }

        public function checkFBStatus():void
        {
            if (this.currentLabel == "Account")
            {
                this.txtFBLink.text = ((FacebookConnect.isLoggedIn) ? "Unlink" : "Link");
            };
        }

        public function closeUnlink():void
        {
            try
            {
                this.rootClass.ui.removeChild(this.passMC);
            }
            catch(e)
            {
            };
        }

        public function onOver(_arg_1:MouseEvent):void
        {
            try
            {
                if (!_arg_1.target.parent.sDesc)
                {
                    return;
                };
                this.toolTipMC.openWith({"str":_arg_1.target.parent.sDesc});
            }
            catch(e)
            {
            };
        }

        public function onOut(_arg_1:MouseEvent):*
        {
            try
            {
                this.toolTipMC.close();
            }
            catch(e)
            {
            };
        }

        public function orderName(_arg_1:*, _arg_2:*):int
        {
            var _local_3:* = this.sortKey(_arg_1["strName"]);
            var _local_4:* = this.sortKey(_arg_2["strName"]);
            if (_local_3 < _local_4)
            {
                return (-1);
            };
            if (_local_3 > _local_4)
            {
                return (1);
            };
            return (0);
        }

        private function sortKey(_arg_1:String):String
        {
            if (_arg_1.indexOf("Mobile UI Size") == 0)
            {
                return ("Mobile ControlsuFFFE");
            };
            if (_arg_1 == "Quick Actions")
            {
                return ("KeybindsuFFFF");
            };
            return ((_arg_1 == "Gamepad Controls") ? "Mobile ControlsuFFFF" : _arg_1);
        }

        private function sectionOf(_arg_1:String):String
        {
            var _local_2:int = _arg_1.indexOf(": ");
            var _local_3:String = SECTION_OF[((_local_2 > 0) ? _arg_1.substr(0, _local_2) : _arg_1)];
            return ((_local_3 != null) ? _local_3 : "Other");
        }

        private function addRow(_arg_1:Object, _arg_2:Number, _arg_3:Number, _arg_4:int):int
        {
            var _local_5:*;
            if (_arg_1.hasOwnProperty("special"))
            {
                this.optItem = new listOptionsItemTxt(this.rootClass, _arg_1.sDesc);
            }
            else
            {
                if ((((_arg_1.hasOwnProperty("extra")) && (_arg_1.extra is String)) || (_arg_1.btn == true)))
                {
                    this.optItem = new listOptionsItemBtn(this.rootClass, _arg_1.sDesc);
                }
                else
                {
                    this.optItem = new listOptionsItem(this.rootClass, _arg_1.bEnabled, _arg_1.sDesc);
                };
            };
            this.optItem.txtName.text = _arg_1.strName;
            _local_5 = this.optionList.addChild(this.optItem);
            _local_5.x = _arg_2;
            _local_5.y = (_arg_3 + _arg_4);
            _local_5.addEventListener(MouseEvent.MOUSE_OVER, this.onOver, false, 0, true);
            _local_5.addEventListener(MouseEvent.MOUSE_OUT, this.onOut, false, 0, true);
            _arg_4 = (_arg_4 + 35);
            if (!((_arg_1.hasOwnProperty("extra")) && (_arg_1.extra is Array)))
            {
                return (_arg_4);
            };
            var _local_6:int;
            while (_local_6 < _arg_1.extra.length)
            {
                if (_arg_1.extra[_local_6].hasOwnProperty("extra"))
                {
                    this.optItem = new listOptionsItemExtraBtn(this.rootClass, _arg_1.extra[_local_6].sDesc);
                }
                else
                {
                    this.optItem = new listOptionsItemExtra(this.rootClass, _arg_1.extra[_local_6].bEnabled, _arg_1.extra[_local_6].sDesc);
                };
                this.optItem.txtName.text = _arg_1.extra[_local_6].strName;
                _local_5 = this.optionList.addChild(this.optItem);
                _local_5.x = (_arg_2 + 9);
                _local_5.y = (_arg_3 + _arg_4);
                _local_5.addEventListener(MouseEvent.MOUSE_OVER, this.onOver, false, 0, true);
                _local_5.addEventListener(MouseEvent.MOUSE_OUT, this.onOut, false, 0, true);
                _arg_4 = (_arg_4 + 35);
                _local_6++;
            };
            return (_arg_4);
        }

        public function redraw(_arg_1:Array):void
        {
            var _local_5:String;
            var _local_6:Boolean;
            var _local_7:int;
            var _local_8:RowHeader;
            this.bg2.SBar.h.y = 0;
            if (this.optionList != null)
            {
                this.optionList.removeEventListener(Event.ENTER_FRAME, this.hEF);
                this.optionList.removeEventListener(Event.ENTER_FRAME, this.dEF);
                this.bg2.removeChild(this.optionList);
                this.optionList = null;
            };
            this.optionList = this.bg2.addChild(new MovieClip());
            this.Len = _arg_1.length;
            _arg_1.sort(this.orderName);
            var _local_2:Number = this.bg2.cntMask.x;
            var _local_3:Number = this.bg2.cntMask.y;
            var _local_4:int;
            for each (_local_5 in SECTIONS)
            {
                _local_6 = true;
                _local_7 = 0;
                while (_local_7 < this.Len)
                {
                    this.optObj = _arg_1[_local_7];
                    if (this.sectionOf(this.optObj.strName) == _local_5)
                    {
                        if (!((this.optObj.hasOwnProperty("minAccess")) && (Game.objLogin.iAccess < this.optObj.minAccess)))
                        {
                            if (_local_6)
                            {
                                _local_8 = new RowHeader(_local_5, 288);
                                _local_8.x = _local_2;
                                _local_8.y = (_local_3 + _local_4);
                                this.optionList.addChild(_local_8);
                                _local_4 = (_local_4 + RowHeader.H);
                                _local_6 = false;
                            };
                            _local_4 = this.addRow(this.optObj, _local_2, _local_3, _local_4);
                        };
                    };
                    _local_7++;
                };
            };
            this.optionList.mask = this.bg2.cntMask;
            this.mDown = false;
            this.hRun = (this.bg2.SBar.b.height - this.bg2.SBar.h.height);
            this.dRun = ((this.optionList.height - this.bg2.cntMask.height) + 5);
            this.oy = this.optionList.y;
            this.optionList.addEventListener(Event.ENTER_FRAME, this.hEF, false, 0, true);
            this.optionList.addEventListener(Event.ENTER_FRAME, this.dEF, false, 0, true);
        }

        public function onSearch(_arg_1:Event):void
        {
            this.rootClass.initlitePref();
            var _local_2:Number = 0;
            var _local_3:Array = [];
            var _local_4:int;
            while (_local_4 < this.rootClass.litePref.length)
            {
                if (this.optionMatches(this.rootClass.litePref[_local_4], this.bg2.txtSearch.text.toLowerCase()))
                {
                    _local_3.push(this.rootClass.litePref[_local_4]);
                    _local_2 = (_local_2 + ((this.rootClass.litePref[_local_4].extra) ? (1 + this.rootClass.litePref[_local_4].extra.length) : 1));
                };
                _local_4++;
            };
            this.redraw(((this.bg2.txtSearch.text) ? _local_3 : this.rootClass.litePref));
            _local_3 = null;
            this.refreshSearchChrome();
            if (this.optionList.height <= (this.bg2.cntMask.height + 2))
            {
                this.bg2.SBar.h.removeEventListener(MouseEvent.MOUSE_DOWN, this.onScrDown);
                this.bg2.removeEventListener(MouseEvent.MOUSE_UP, this.onScrUp);
                this.bg2.removeEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel);
            }
            else
            {
                if (!this.bg2.SBar.h.hasEventListener(MouseEvent.MOUSE_DOWN))
                {
                    this.bg2.SBar.h.addEventListener(MouseEvent.MOUSE_DOWN, this.onScrDown, false, 0, true);
                    this.bg2.addEventListener(MouseEvent.MOUSE_UP, this.onScrUp, false, 0, true);
                    this.bg2.addEventListener(MouseEvent.MOUSE_WHEEL, this.onWheel, false, 0, true);
                };
            };
        }

        private function optionMatches(_arg_1:Object, _arg_2:String):Boolean
        {
            var _local_3:Object;
            if (String(_arg_1.strName).toLowerCase().indexOf(_arg_2) > -1)
            {
                return (true);
            };
            if (!(_arg_1.extra is Array))
            {
                return (false);
            };
            for each (_local_3 in _arg_1.extra)
            {
                if (String(_local_3.strName).toLowerCase().indexOf(_arg_2) > -1)
                {
                    return (true);
                };
            };
            return (false);
        }

        private function onWheel(_arg_1:MouseEvent):void
        {
            var _local_2:*;
            _local_2 = this.bg2.SBar;
            _local_2.h.y = (int(this.bg2.SBar.h.y) + ((_arg_1.delta * 3) * -1));
            if ((_local_2.h.y + _local_2.h.height) > _local_2.b.height)
            {
                _local_2.h.y = int((_local_2.b.height - _local_2.h.height));
            };
            if (_local_2.h.y < 0)
            {
                _local_2.h.y = 0;
            };
        }

        private function touchMax():Number
        {
            if ((((!(this.bg2.SBar.h.hasEventListener(MouseEvent.MOUSE_DOWN))) || (this.hRun <= 0)) || (this.dRun <= 0)))
            {
                return (0);
            };
            return (this.dRun);
        }

        private function touchGet():Number
        {
            if (this.hRun <= 0)
            {
                return (0);
            };
            return (((this.bg2.SBar.h.y - 1) / this.hRun) * this.dRun);
        }

        private function touchSet(_arg_1:Number):void
        {
            if (((((this.mDown) || (this.sbTouch)) || (this.hRun <= 0)) || (this.dRun <= 0)))
            {
                return;
            };
            this.bg2.SBar.h.y = (1 + ((_arg_1 / this.dRun) * this.hRun));
        }

        private function onScrDown(_arg_1:MouseEvent):*
        {
            this.mbY = int(mouseY);
            this.mhY = int(this.bg2.SBar.h.y);
            this.mDown = true;
        }

        private function onScrUp(_arg_1:MouseEvent):void
        {
            this.mDown = false;
        }

        private function hEF(_arg_1:Event):*
        {
            var _local_2:*;
            if (this.mDown)
            {
                _local_2 = this.bg2.SBar;
                this.mbD = (int(mouseY) - this.mbY);
                _local_2.h.y = (this.mhY + this.mbD);
                if (((_local_2.h.y + 1) + _local_2.h.height) > (_local_2.b.height + 1))
                {
                    _local_2.h.y = int(((_local_2.b.height + 1) - _local_2.h.height));
                };
                if (_local_2.h.y < 1)
                {
                    _local_2.h.y = 1;
                };
            };
        }

        private function buildScrollbar():void
        {
            if (((!(this.sbTrack == null)) && (this.sbTrack.parent == this.bg2)))
            {
                this.syncThumb();
                return;
            };
            var _local_1:* = this.bg2.SBar;
            var _local_2:Number = (this.bg2.cntMask.y + 2);
            var _local_3:Number = ((this.bg2.cntMask.y + this.bg2.cntMask.height) - 2);
            _local_1.visible = false;
            this.bg2.a1.visible = false;
            this.bg2.a2.visible = false;
            this.sbTrack = new Sprite();
            this.sbThumb = new Sprite();
            this.sbThumb.buttonMode = true;
            this.sbTrack.addChild(this.sbThumb);
            this.sbTrack.x = Math.round((_local_1.x + ((_local_1.width - 8) / 2)));
            this.sbTrack.y = Math.round(_local_2);
            this.sbTrackH = Math.round((_local_3 - _local_2));
            var _local_4:Graphics = this.sbTrack.graphics;
            _local_4.beginFill(0x1A1A1A);
            _local_4.drawRoundRect(0, 0, 8, this.sbTrackH, 8, 8);
            _local_4.endFill();
            this.bg2.addChild(this.sbTrack);
            this.sbTrack.addEventListener(MouseEvent.MOUSE_DOWN, this.onTrackDown, false, 0, true);
            this.bg2.addEventListener(MouseEvent.MOUSE_DOWN, this.onBgDown, true, 1, true);
            this.syncThumb();
        }

        private function onBgDown(_arg_1:MouseEvent):void
        {
            var _local_2:DisplayObject = (_arg_1.target as DisplayObject);
            this.sbTouch = (((!(_local_2 == null)) && (!(this.sbTrack == null))) && ((_local_2 == this.sbTrack) || (this.sbTrack.contains(_local_2))));
        }

        private function scrollable():Boolean
        {
            return (((this.bg2.SBar.h.hasEventListener(MouseEvent.MOUSE_DOWN)) && (this.hRun > 0)) && (this.dRun > 0));
        }

        private function syncThumb():void
        {
            var _local_4:Matrix;
            var _local_5:Graphics;
            if (this.sbTrack == null)
            {
                return;
            };
            this.sbTrack.visible = this.scrollable();
            if (!this.sbTrack.visible)
            {
                return;
            };
            var _local_1:Number = this.bg2.cntMask.height;
            var _local_2:int = int(int(((this.sbTrackH * _local_1) / (this.dRun + _local_1))));
            if (_local_2 < 24)
            {
                _local_2 = 24;
            };
            if (_local_2 > this.sbTrackH)
            {
                _local_2 = this.sbTrackH;
            };
            if (_local_2 != this.sbThumbH)
            {
                this.sbThumbH = _local_2;
                _local_4 = new Matrix();
                _local_4.createGradientBox(8, _local_2, 0, 0, 0);
                _local_5 = this.sbThumb.graphics;
                _local_5.clear();
                _local_5.lineStyle(1, 13145646, 1, true);
                _local_5.beginGradientFill(GradientType.LINEAR, [0x880000, 0xD80000, 0x880000], [1, 1, 1], [0, 127, 0xFF], _local_4);
                _local_5.drawRoundRect(0, 0, 8, _local_2, 8, 8);
                _local_5.endFill();
            };
            var _local_3:Number = ((this.bg2.SBar.h.y - 1) / this.hRun);
            if (_local_3 < 0)
            {
                _local_3 = 0;
            }
            else
            {
                if (_local_3 > 1)
                {
                    _local_3 = 1;
                };
            };
            this.sbThumb.y = Math.round(((this.sbTrackH - this.sbThumbH) * _local_3));
        }

        private function setRatio(_arg_1:Number):void
        {
            if (_arg_1 < 0)
            {
                _arg_1 = 0;
            }
            else
            {
                if (_arg_1 > 1)
                {
                    _arg_1 = 1;
                };
            };
            this.bg2.SBar.h.y = (1 + (_arg_1 * this.hRun));
            this.syncThumb();
        }

        private function onTrackDown(_arg_1:MouseEvent):void
        {
            if (!this.scrollable())
            {
                return;
            };
            if (_arg_1.target == this.sbThumb)
            {
                this.endThumbDrag();
                this.sbDragOff = (this.sbTrack.mouseY - this.sbThumb.y);
                this.sbStage = stage;
                if (this.sbStage != null)
                {
                    this.sbStage.addEventListener(MouseEvent.MOUSE_MOVE, this.onThumbMove, false, 0, true);
                    this.sbStage.addEventListener(MouseEvent.MOUSE_UP, this.onThumbUp, false, 0, true);
                };
                return;
            };
            var _local_2:Number = ((this.bg2.cntMask.height / this.dRun) * 0.9);
            var _local_3:Number = ((this.bg2.SBar.h.y - 1) / this.hRun);
            this.setRatio((_local_3 + ((this.sbTrack.mouseY < this.sbThumb.y) ? -(_local_2) : _local_2)));
        }

        private function onThumbMove(_arg_1:MouseEvent):void
        {
            var _local_2:Number = (this.sbTrackH - this.sbThumbH);
            if (_local_2 <= 0)
            {
                return;
            };
            this.setRatio(((this.sbTrack.mouseY - this.sbDragOff) / _local_2));
            _arg_1.updateAfterEvent();
        }

        private function onThumbUp(_arg_1:MouseEvent):void
        {
            this.endThumbDrag();
        }

        private function endThumbDrag():void
        {
            if (this.sbStage == null)
            {
                return;
            };
            this.sbStage.removeEventListener(MouseEvent.MOUSE_MOVE, this.onThumbMove);
            this.sbStage.removeEventListener(MouseEvent.MOUSE_UP, this.onThumbUp);
            this.sbStage = null;
        }

        private function buildSearch():void
        {
            var _local_11:DisplayObject;
            if (((!(this.searchBox == null)) && (this.searchBox.parent == this.bg2)))
            {
                this.drawSearchBox(false, this.bg2.cntMask.width, 28);
                this.refreshSearchChrome();
                return;
            };
            var _local_1:TextField = this.bg2.txtSearch;
            var _local_2:* = _local_1.getBounds(this.bg2);
            var _local_3:int;
            while (_local_3 < this.bg2.numChildren)
            {
                _local_11 = this.bg2.getChildAt(_local_3);
                if (((_local_11 is Shape) && (_local_11.getBounds(this.bg2).intersects(_local_2))))
                {
                    _local_11.visible = false;
                };
                _local_3++;
            };
            var _local_4:Number = this.bg2.cntMask.x;
            var _local_5:Number = this.bg2.cntMask.width;
            var _local_6:int = 28;
            var _local_7:Number = Math.round((_local_2.y + ((_local_2.height - _local_6) / 2)));
            this.searchBox = new Sprite();
            this.searchBox.x = _local_4;
            this.searchBox.y = _local_7;
            this.bg2.addChildAt(this.searchBox, this.bg2.getChildIndex(_local_1));
            this.drawSearchBox(false, _local_5, _local_6);
            var _local_8:Shape = new Shape();
            _local_8.graphics.lineStyle(2, 0x8A8A8A, 1, true);
            _local_8.graphics.drawCircle(15, 13, 5);
            _local_8.graphics.moveTo(19, 17);
            _local_8.graphics.lineTo(23, 21);
            this.searchBox.addChild(_local_8);
            this.searchHint = MailArt.tf(13, 0x777777);
            this.searchHint.text = "Search options";
            this.searchHint.x = 30;
            this.searchHint.y = Math.round(((_local_6 - this.searchHint.height) / 2));
            this.searchBox.addChild(this.searchHint);
            var _local_9:TextFormat = new TextFormat("Arial", 13, 0xFFFFFF);
            _local_1.defaultTextFormat = _local_9;
            _local_1.setTextFormat(_local_9);
            _local_1.x = (_local_4 + 28);
            _local_1.width = ((_local_5 - 28) - 26);
            _local_1.height = 20;
            _local_1.y = (_local_7 + Math.round(((_local_6 - 20) / 2)));
            _local_1.addEventListener(FocusEvent.FOCUS_IN, this.onSearchFocus, false, 0, true);
            _local_1.addEventListener(FocusEvent.FOCUS_OUT, this.onSearchFocus, false, 0, true);
            this.searchClear = new Sprite();
            this.searchClear.buttonMode = true;
            var _local_10:Graphics = this.searchClear.graphics;
            _local_10.beginFill(0x3A3A3A);
            _local_10.drawCircle(0, 0, 8);
            _local_10.endFill();
            _local_10.lineStyle(2, 0xDDDDDD, 1, true);
            _local_10.moveTo(-3, -3);
            _local_10.lineTo(3, 3);
            _local_10.moveTo(3, -3);
            _local_10.lineTo(-3, 3);
            this.searchClear.x = ((_local_4 + _local_5) - 15);
            this.searchClear.y = (_local_7 + (_local_6 / 2));
            this.searchClear.addEventListener(MouseEvent.CLICK, this.onSearchClear, false, 0, true);
            this.bg2.addChild(this.searchClear);
            this.refreshSearchChrome();
        }

        private function drawSearchBox(_arg_1:Boolean, _arg_2:Number, _arg_3:int):void
        {
            var _local_4:Graphics = this.searchBox.graphics;
            _local_4.clear();
            _local_4.lineStyle(1, ((_arg_1) ? 13145646 : 0x3A3A3A), 1, true);
            _local_4.beginFill(657930);
            _local_4.drawRoundRect(0, 0, _arg_2, _arg_3, _arg_3, _arg_3);
            _local_4.endFill();
        }

        private function onSearchFocus(_arg_1:FocusEvent):void
        {
            this.drawSearchBox((_arg_1.type == FocusEvent.FOCUS_IN), this.bg2.cntMask.width, 28);
        }

        private function onSearchClear(_arg_1:MouseEvent):void
        {
            this.bg2.txtSearch.text = "";
            this.bg2.txtSearch.dispatchEvent(new Event(Event.CHANGE));
            if (stage != null)
            {
                stage.focus = this.bg2.txtSearch;
            };
        }

        private function refreshSearchChrome():void
        {
            if (this.searchHint == null)
            {
                return;
            };
            var _local_1:* = (this.bg2.txtSearch.text.length == 0);
            this.searchHint.visible = _local_1;
            this.searchClear.visible = (!(_local_1));
        }

        private function dEF(_arg_1:Event):*
        {
            this.syncThumb();
            var _local_2:* = this.bg2.SBar;
            var _local_3:* = this.optionList;
            var _local_4:* = (-(_local_2.h.y - 1) / this.hRun);
            var _local_5:* = (int((_local_4 * this.dRun)) + this.oy);
            if (Math.abs((_local_5 - _local_3.y)) > 0.2)
            {
                _local_3.y = (_local_3.y + ((_local_5 - _local_3.y) / 4));
            }
            else
            {
                _local_3.y = _local_5;
            };
        }

        internal function frame1():*
        {
            this.setUpFrame(this.currentLabel);
            stop();
        }

        internal function frame10():*
        {
            this.setUpFrame(this.currentLabel);
            stop();
        }

        internal function frame18():*
        {
            this.setUpFrame(this.currentLabel);
            stop();
        }

        internal function frame26():*
        {
            this.setUpFrame(this.currentLabel);
            stop();
        }


    }
}//package 

