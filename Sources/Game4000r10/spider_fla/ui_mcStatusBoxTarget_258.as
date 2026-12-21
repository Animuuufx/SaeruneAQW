// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.ui_mcStatusBoxTarget_258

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

    public dynamic class ui_mcStatusBoxTarget_258 extends MovieClip 
    {

        public var HP:MovieClip;
        public var MP:MovieClip;
        public var btnOption:SimpleButton;
        public var mcHead:MovieClip;
        public var pvpIcon:MovieClip;
        public var stars:MovieClip;
        public var strClass:TextField;
        public var strLevel:TextField;
        public var strName:TextField;

        public function ui_mcStatusBoxTarget_258()
        {
            addFrameScript(0, this.frame1);
        }

        internal function frame1():*
        {
            this.mcHead.backhair.visible = false;
        }


    }
}//package spider_fla

