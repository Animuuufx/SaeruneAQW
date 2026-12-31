// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.ui_mcStatusBox_222

package spider_fla
{
    import flash.display.MovieClip;
    import liteAssets.draw.iconDrops;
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

    public dynamic class ui_mcStatusBox_222 extends MovieClip 
    {

        public var HP:MovieClip;
        public var MP:MovieClip;
        public var SP:MovieClip;
        public var iconBoostCP:MovieClip;
        public var iconBoostG:MovieClip;
        public var iconBoostRep:MovieClip;
        public var iconBoostXP:MovieClip;
        public var iconDrops:liteAssets.draw.iconDrops;
        public var mcHead:MovieClip;
        public var partyLead:MovieClip;
        public var pvpIcon:MovieClip;
        public var strClass:TextField;
        public var strLevel:TextField;
        public var strName:TextField;

        public function ui_mcStatusBox_222()
        {
            addFrameScript(0, this.frame1);
        }

        internal function frame1():*
        {
            this.mcHead.backhair.visible = false;
        }


    }
}//package spider_fla

