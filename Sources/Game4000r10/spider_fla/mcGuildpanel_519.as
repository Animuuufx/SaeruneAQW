// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.mcGuildpanel_519

package spider_fla
{
    import flash.display.MovieClip;
    import flash.display.SimpleButton;
    import flash.text.TextField;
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

    public dynamic class mcGuildpanel_519 extends MovieClip 
    {

        public var __id0_:MovieClip;
        public var bg:MovieClip;
        public var btnClose:SimpleButton;
        public var cntMask:MovieClip;
        public var frame:MovieClip;
        public var guildDisplay:MovieClip;
        public var mcBuyButtons:MovieClip;
        public var scr:MovieClip;
        public var tMemCount:TextField;
        public var tSlots:TextField;
        public var tTitle:TextField;

        public function mcGuildpanel_519()
        {
            this.__setProp___id0__mcGuildpanel_tTitle_0();
        }

        internal function __setProp___id0__mcGuildpanel_tTitle_0():*
        {
            try
            {
                this.__id0_["componentInspectorSetting"] = true;
            }
            catch(e:Error)
            {
            };
            this.__id0_.strAction = "loadSWF";
            this.__id0_.bitQS = false;
            this.__id0_.intQS = 54;
            this.__id0_.intVal = 0;
            this.__id0_.qsType = "Gray";
            this.__id0_.strLabel = "";
            this.__id0_.strFrame = "Enter";
            this.__id0_.strPad = "Spawn";
            this.__id0_.strString = "events/TMBG/Cutscene-TMBG-1.swf";
            this.__id0_.intID = 1;
            this.__id0_.bitCloseFront = false;
            this.__id0_.bitCloseUI = false;
            this.__id0_.intMinLevel = 1;
            this.__id0_.bitMemberOnly = false;
            this.__id0_.strRestriction = "All";
            this.__id0_.msg = "";
            this.__id0_.altLabel = "";
            try
            {
                this.__id0_["componentInspectorSetting"] = false;
            }
            catch(e:Error)
            {
            };
        }


    }
}//package spider_fla

