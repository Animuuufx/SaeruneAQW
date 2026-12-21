// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.cMenu_cnt_572

package spider_fla
{
    import flash.display.MovieClip;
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

    public dynamic class cMenu_cnt_572 extends MovieClip 
    {

        public var bg:MovieClip;
        public var iproto:cProto;
        public var mHi:MovieClip;

        public function cMenu_cnt_572()
        {
            addFrameScript(0, this.frame1, 19, this.frame20);
        }

        internal function frame1():*
        {
            stop();
        }

        internal function frame20():*
        {
            MovieClip(parent).gotoAndPlay("out");
            gotoAndStop("hold");
        }


    }
}//package spider_fla

