// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//cMenuMC

package 
{
    import flash.display.MovieClip;
    import flash.geom.ColorTransform;
    import flash.events.MouseEvent;
    import liteAssets.draw.charPage;
    import flash.display.*;
    import flash.events.*;
    import flash.text.*;
    import flash.net.*;
    import liteAssets.draw.*;

    public class cMenuMC extends MovieClip 
    {

        public var cnt:MovieClip;
        internal var world:MovieClip;
        internal var fData:Object = null;
        internal var isOpen:Boolean = false;
        internal var fMode:String;
        internal var mc:MovieClip;
        internal var rootClass:MovieClip;
        internal var iHi:Number = -1;
        internal var iSel:Number = -1;
        internal var iCT:ColorTransform;

        public function cMenuMC()
        {
            addFrameScript(0, this.frame1, 4, this.frame5, 9, this.frame10);
            this.mc = MovieClip(this);
            this.rootClass = MovieClip(stage.getChildAt(0));
            this.mc.cnt.iproto.visible = false;
            this.mc.addEventListener(MouseEvent.MOUSE_OVER, this.mouseOn);
            this.mc.addEventListener(MouseEvent.MOUSE_OUT, this.mouseOut);
            this.fData = {};
            this.fData.params = {};
            this.fData.user = ["Char Page", "Is Staff?", "Hide Helm", "Hide Cape", "Hide Weapon", "Hide Player", "Whisper", "Add Friend", "Go To", "Invite", "Report", "Delete Friend", "Ignore", "Close"];
            this.fData.friend = ["Char Page", "Is Staff?", "Whisper", "Add Friend", "Go To", "Invite", "Report", "Delete Friend", "Ignore", "Close"];
            this.fData.party = ["Char Page", "Whisper", "Add Friend", "Go To", "Remove", "Summon", "Promote", "Report", "Delete Friend", "Ignore", "Close"];
            this.fData.self = ["Char Page", "Reputation", "Leave Party", "Disband Party", "Close"];
            this.fData.pvpqueue = ["Leave Queue", "Close"];
            this.fData.offline = ["Char Page", "Delete Friend", "Close"];
            this.fData.ignored = ["Unignore", "Close"];
            this.fData.mons = ["View Drops", "Wiki Monster", "Hide Monster", "Close"];
            this.fData.cl = [];
            this.fData.clc = [];
        }

        public function fOpenWith(_arg_1:*, _arg_2:*):*
        {
            var _local_7:*;
            var _local_8:*;
            var _local_9:*;
            this.isOpen = true;
            this.fMode = _arg_1.toLowerCase();
            this.fData.params = _arg_2;
            this.mc.cnt.mHi.visible = false;
            this.iCT = this.mc.cnt.mHi.transform.colorTransform;
            this.iCT.color = 13434675;
            this.mc.cnt.mHi.transform.colorTransform = this.iCT;
            var _local_3:int;
            _local_3 = 0;
            while (_local_3 < 13)
            {
                _local_7 = this.mc.cnt.getChildByName(("i" + _local_3));
                if (_local_7 != null)
                {
                    _local_7.removeEventListener(MouseEvent.CLICK, this.itemClick);
                    _local_7.removeEventListener(MouseEvent.MOUSE_OVER, this.itemMouseOver);
                    this.mc.cnt.removeChild(_local_7);
                };
                _local_3++;
            };
            var _local_4:* = 0;
            delete this.fData.cl;
            delete this.fData.clc;
            var _local_5:* = this.fData.params.strUsername.toLowerCase();
            var _local_6:* = this.rootClass.world.uoTree[_local_5];
            this.fData.cl = this.rootClass.copyObj(this.fData[this.fMode]);
            this.fData.clc = [];
            _local_3 = 0;
            while (_local_3 < this.fData.cl.length)
            {
                if (((this.fData.cl[_local_3] == "Add Friend") && (this.rootClass.world.myAvatar.isFriend(this.fData.params.ID))))
                {
                    this.fData.cl.splice(_local_3, 1);
                    _local_3--;
                };
                if (((this.fData.cl[_local_3] == "Delete Friend") && (!(this.rootClass.world.myAvatar.isFriend(this.fData.params.ID)))))
                {
                    this.fData.cl.splice(_local_3, 1);
                    _local_3--;
                };
                _local_3++;
            };
            _local_3 = 0;
            while (_local_3 < this.fData.cl.length)
            {
                if (_local_5 == this.rootClass.sfc.myUserName)
                {
                };
                if (this.rootClass.world.getAvatarByUserName(_local_5))
                {
                    if (((this.fData.cl[_local_3] == "Ignore") && (this.rootClass.chatF.isIgnored(_local_5))))
                    {
                        this.fData.cl[_local_3] = "Unignore";
                    };
                    if (((this.fData.cl[_local_3] == "Hide Helm") && (!(this.rootClass.world.getAvatarByUserName(_local_5).pMC.mcChar.head.helm.visible))))
                    {
                        this.fData.cl[_local_3] = "Show Helm";
                    };
                    if (((this.fData.cl[_local_3] == "Hide Cape") && (!(this.rootClass.world.getAvatarByUserName(_local_5).pMC.mcChar.cape.visible))))
                    {
                        this.fData.cl[_local_3] = "Show Cape";
                    };
                    if (((this.fData.cl[_local_3] == "Hide Player") && (!(this.rootClass.world.getAvatarByUserName(_local_5).pMC.mcChar.visible))))
                    {
                        this.fData.cl[_local_3] = "Show Player";
                    };
                    if (((this.fData.cl[_local_3] == "Hide Weapon") && (!(this.rootClass.world.getAvatarByUserName(_local_5).pMC.mcChar.weapon.visible))))
                    {
                        this.fData.cl[_local_3] = "Show Weapon";
                    };
                };
                if (this.fData.params.target)
                {
                    if (((this.fData.cl[_local_3] == "Freeze Monster") && (this.fData.params.target.noMove)))
                    {
                        this.fData.cl[_local_3] = "UnFreeze Monster";
                    };
                    if (((this.fData.cl[_local_3] == "Hide Monster") && (!(this.fData.params.target.getChildAt(1).visible))))
                    {
                        this.fData.cl[_local_3] = "Show Monster";
                    };
                };
                _local_8 = this.mc.cnt.addChild(new cProto());
                _local_8.name = ("i" + _local_3);
                _local_8.y = (this.mc.cnt.iproto.y + (_local_3 * 14));
                this.iCT = _local_8.transform.colorTransform;
                _local_9 = true;
                switch (this.fData.cl[_local_3].toLowerCase())
                {
                    case "add friend":
                        if ((((!(this.rootClass.world.getAvatarByUserName(_local_5) == null)) && (!(this.rootClass.world.getAvatarByUserName(_local_5).objData == null))) && ((this.rootClass.world.getAvatarByUserName(_local_5).isStaff()) && (!(this.rootClass.world.myAvatar.isStaff())))))
                        {
                            _local_9 = false;
                        };
                        break;
                    case "go to":
                        if (!((this.rootClass.world.isPartyMember(_local_5)) || (this.rootClass.world.myAvatar.isFriend(this.fData.params.ID))))
                        {
                            _local_9 = false;
                        };
                        break;
                    case "ignore":
                        if (_local_5 == this.rootClass.sfc.myUserName)
                        {
                            _local_9 = false;
                        };
                        break;
                    case "invite":
                        if ((((((((_local_5 == this.rootClass.sfc.myUserName) || (_local_6 == null)) || (((!(this.rootClass.world.getAvatarByUserName(_local_5) == null)) && (!(this.rootClass.world.getAvatarByUserName(_local_5).objData == null))) && ((this.rootClass.world.getAvatarByUserName(_local_5).isStaff()) && (!(this.rootClass.world.myAvatar.isStaff()))))) || (this.rootClass.world.isPartyFull())) || (this.rootClass.world.isPartyMember(this.fData.params.strUsername))) || ((this.rootClass.world.bPvP) && (!(_local_6.pvpTeam == this.rootClass.world.myAvatar.dataLeaf.pvpTeam)))) || ((this.rootClass.world.partyMembers.length > 0) && (!(this.rootClass.world.partyOwner.toLowerCase() == this.rootClass.sfc.myUserName)))))
                        {
                            _local_9 = false;
                        };
                        break;
                    case "leave party":
                        if (this.rootClass.world.partyMembers.length == 0)
                        {
                            _local_9 = false;
                        };
                        break;
                    case "remove":
                        if (this.rootClass.world.partyOwner.toLowerCase() != this.rootClass.sfc.myUserName)
                        {
                            this.fData.cl[_local_3] = "Leave Party";
                        };
                        break;
                    case "private: on":
                    case "private: off":
                    case "promote":
                        if (this.rootClass.world.partyOwner != this.rootClass.world.myAvatar.objData.strUsername)
                        {
                            _local_9 = false;
                        };
                        break;
                    case "inspect":
                        if (((_local_6 == null) || (!(_local_6.strFrame == this.rootClass.world.strFrame))))
                        {
                            _local_9 = false;
                        };
                        break;
                };
                if (_local_9)
                {
                    this.iCT.color = 0x999999;
                    _local_8.addEventListener(MouseEvent.CLICK, this.itemClick, false, 0, true);
                    _local_8.buttonMode = true;
                }
                else
                {
                    this.iCT.color = 0x666666;
                };
                _local_8.addEventListener(MouseEvent.MOUSE_OVER, this.itemMouseOver, false, 0, true);
                this.fData.clc.push(this.iCT.color);
                _local_8.ti.text = this.fData.cl[_local_3];
                if (_local_8.ti.textWidth > _local_4)
                {
                    _local_4 = _local_8.ti.textWidth;
                };
                _local_8.transform.colorTransform = this.iCT;
                _local_8.ti.width = (_local_8.ti.textWidth + 5);
                _local_8.hit.width = ((_local_8.ti.x + _local_8.ti.textWidth) + 2);
                _local_3++;
            };
            this.mc.cnt.bg.height = (this.mc.cnt.getChildByName(String(("i" + (this.fData.cl.length - 1)))).y + 26);
            this.mc.cnt.bg.width = (_local_4 + 20);
            this.mc.x = (MovieClip(parent).mouseX - 5);
            this.mc.y = (MovieClip(parent).mouseY - 5);
            if ((this.mc.x + this.mc.cnt.bg.width) > 960)
            {
                this.mc.x = (MovieClip(parent).mouseX - this.mc.cnt.bg.width);
            };
            if ((this.mc.y + this.mc.cnt.bg.height) > 500)
            {
                this.mc.y = (500 - this.mc.cnt.bg.height);
            };
            this.mc.gotoAndPlay("in");
        }

        public function fClose():*
        {
            this.isOpen = false;
            if (this.mc.currentFrame != 1)
            {
                if (this.mc.currentFrame == 10)
                {
                    this.mc.gotoAndPlay("out");
                }
                else
                {
                    this.mc.gotoAndStop("hold");
                };
            };
        }

        private function itemMouseOver(_arg_1:MouseEvent):*
        {
            var _local_4:*;
            var _local_2:* = MovieClip(_arg_1.currentTarget);
            this.iHi = int(_local_2.name.substr(1));
            var _local_3:int;
            _local_3 = 0;
            while (_local_3 < this.fData.cl.length)
            {
                _local_4 = this.mc.cnt.getChildByName(("i" + _local_3));
                this.iCT = _local_4.transform.colorTransform;
                if (_local_3 == this.iHi)
                {
                    if (_local_2.hasEventListener(MouseEvent.CLICK))
                    {
                        this.iCT.color = 0xFFFFFF;
                        this.cnt.mHi.visible = true;
                        this.cnt.mHi.y = (_local_4.y + 3);
                    }
                    else
                    {
                        this.cnt.mHi.visible = false;
                    };
                }
                else
                {
                    this.iCT.color = this.fData.clc[_local_3];
                };
                _local_4.transform.colorTransform = this.iCT;
                _local_3++;
            };
        }

        private function itemClick(e:MouseEvent):*
        {
            var action:String;
            var strUsername:String;
            var playerMC:* = undefined;
            var mDrops:* = undefined;
            var mcCharPage:charPage;
            var modal:* = undefined;
            var modalO:* = undefined;
            var nam:String;
            var val:int;
            var ti:* = MovieClip(e.currentTarget);
            this.iSel = int(ti.name.substr(1));
            this.iCT = this.mc.cnt.mHi.transform.colorTransform;
            this.iCT.color = 16763955;
            this.mc.cnt.mHi.transform.colorTransform = this.iCT;
            this.fClose();
            action = this.fData.cl[this.iSel];
            strUsername = this.fData.params.strUsername;
            switch (action.toLowerCase())
            {
                case "view drops":
                    this.rootClass.mixer.playSound("Click");
                    mDrops = new monsterDrops(this.rootClass, this.fData.params.ID, this.fData.params.strUsername);
                    try
                    {
                        this.rootClass.ui.addChildAt(mDrops, this.rootClass.ui.getChildIndex(this.rootClass.ui.ToolTip));
                    }
                    catch(eDrops:Error)
                    {
                        rootClass.ui.addChild(mDrops);
                    };
                    return;
                case "wiki monster":
                    navigateToURL(new URLRequest(("http://aqwwiki.wikidot.com/" + this.fData.params.target.pname.ti.text)), "_blank");
                    return;
                case "freeze monster":
                    this.fData.params.target.noMove = true;
                    return;
                case "unfreeze monster":
                    this.fData.params.target.noMove = false;
                    return;
                case "hide helm":
                    playerMC = this.rootClass.world.getAvatarByUserName(strUsername);
                    playerMC.pMC.mcChar.head.helm.visible = false;
                    playerMC.pMC.mcChar.head.hair.visible = true;
                    playerMC.pMC.mcChar.backhair.visible = playerMC.pMC.bBackHair;
                    return;
                case "show helm":
                    playerMC = this.rootClass.world.getAvatarByUserName(strUsername);
                    playerMC.pMC.mcChar.head.helm.visible = true;
                    playerMC.pMC.mcChar.head.hair.visible = false;
                    playerMC.pMC.mcChar.backhair.visible = false;
                    return;
                case "hide cape":
                    playerMC = this.rootClass.world.getAvatarByUserName(strUsername);
                    playerMC.pMC.mcChar.cape.visible = false;
                    return;
                case "show cape":
                    playerMC = this.rootClass.world.getAvatarByUserName(strUsername);
                    playerMC.pMC.mcChar.cape.visible = true;
                    return;
                case "hide monster":
                    this.fData.params.target.getChildAt(1).visible = false;
                    return;
                case "show monster":
                    this.fData.params.target.getChildAt(1).visible = true;
                    return;
                case "show weapon":
                    playerMC = this.rootClass.world.getAvatarByUserName(strUsername);
                    playerMC.pMC.mcChar.weapon.visible = true;
                    if (playerMC.pMC.pAV.getItemByEquipSlot("Weapon").sType == "Dagger")
                    {
                        playerMC.pMC.mcChar.weaponOff.visible = true;
                    };
                    return;
                case "show player":
                    playerMC = this.rootClass.world.getAvatarByUserName(strUsername);
                    playerMC.pMC.mcChar.visible = true;
                    playerMC.pMC.pname.visible = true;
                    playerMC.pMC.shadow.visible = true;
                    return;
                case "hide weapon":
                    playerMC = this.rootClass.world.getAvatarByUserName(strUsername);
                    playerMC.pMC.mcChar.weapon.visible = false;
                    playerMC.pMC.mcChar.weaponOff.visible = false;
                    return;
                case "hide player":
                    playerMC = this.rootClass.world.getAvatarByUserName(strUsername);
                    playerMC.pMC.mcChar.visible = false;
                    playerMC.pMC.pname.visible = false;
                    playerMC.pMC.shadow.visible = false;
                    return;
                case "char page":
                    this.rootClass.mixer.playSound("Click");
                    mcCharPage = new charPage(this.rootClass, strUsername);
                    this.rootClass.ui.addChild(mcCharPage);
                    return;
                case "is staff?":
                    this.rootClass.world.isModerator(strUsername);
                    return;
                case "reputation":
                    this.rootClass.mixer.playSound("Click");
                    this.rootClass.showFactionInterface();
                    return;
                case "whisper":
                    this.rootClass.chatF.openPMsg(strUsername);
                    return;
                case "ignore":
                    this.rootClass.chatF.ignore(strUsername);
                    this.rootClass.chatF.pushMsg("server", (("You are now ignoring user " + strUsername) + "."), "SERVER", "", 0);
                    return;
                case "unignore":
                    this.rootClass.chatF.unignore(strUsername);
                    this.rootClass.chatF.pushMsg("server", (("User " + strUsername) + " is no longer being ignored."), "SERVER", "", 0);
                    return;
                case "report":
                    this.rootClass.ui.mcPopup.fOpen("Report", {"unm":strUsername});
                    return;
                case "close":
                    if (((this.fMode == "user") || (this.fMode == "party")))
                    {
                        this.rootClass.world.cancelTarget();
                    };
                    return;
                case "add friend":
                    if (this.rootClass.world.myAvatar.friends.length >= this.rootClass.iMaxFriends)
                    {
                        this.rootClass.chatF.pushMsg("server", (("You are too popular! (" + String(this.rootClass.iMaxFriends)) + " friends max)"), "SERVER", "", 0);
                    }
                    else
                    {
                        this.rootClass.world.requestFriend(strUsername);
                    };
                    return;
                case "delete friend":
                    modal = new ModalMC();
                    modalO = {};
                    modalO.strBody = (("Are you sure you want to delete " + strUsername) + " from your friends list?");
                    modalO.params = {
                        "id":this.fData.params.ID,
                        "unm":strUsername
                    };
                    modalO.callback = this.confirmDeleteFriend;
                    modalO.glow = "red,medium";
                    this.rootClass.ui.ModalStack.addChild(modal);
                    modal.init(modalO);
                    return;
                case "go to":
                    this.rootClass.world._SafeStr_1(strUsername);
                    return;
                case "invite":
                    this.rootClass.world.partyInvite(strUsername);
                    return;
                case "remove":
                    this.rootClass.world.partyKick(strUsername);
                    return;
                case "leave party":
                    this.rootClass.world.partyLeave();
                    return;
                case "disband party":
                    this.rootClass.world.partyDisband();
                    return;
                case "private: on":
                case "private: off":
                    nam = action.toLowerCase().split(": ")[0];
                    val = ((action.toLowerCase().split(": ")[1] == "on") ? 1 : 0);
                    this.rootClass.world.partyUpdate(nam, val);
                    return;
                case "promote":
                    this.rootClass.world.partyPromote(strUsername);
                    return;
                case "summon":
                    this.rootClass.world.partySummon(strUsername);
                    return;
                case "leave queue":
                    this.rootClass.world.requestPVPQueue("none");
                    return;
            };
        }

        private function confirmDeleteFriend(_arg_1:Object):*
        {
            if (_arg_1.accept)
            {
                this.rootClass.world.deleteFriend(_arg_1.id, _arg_1.unm);
            };
        }

        private function mouseOn(_arg_1:MouseEvent):*
        {
            MovieClip(_arg_1.currentTarget).cnt.gotoAndStop("hold");
        }

        private function mouseOut(_arg_1:MouseEvent):*
        {
            MovieClip(_arg_1.currentTarget).cnt.gotoAndPlay("out");
        }

        internal function frame1():*
        {
            visible = false;
            stop();
        }

        internal function frame5():*
        {
            visible = true;
        }

        internal function frame10():*
        {
            stop();
        }


    }
}//package 

// _SafeStr_1 = "goto" (String#5678)


