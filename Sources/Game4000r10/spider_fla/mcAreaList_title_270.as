// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.mcAreaList_title_270

package spider_fla
{
    import flash.display.MovieClip;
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

    public dynamic class mcAreaList_title_270 extends MovieClip 
    {

        public var bMinMax:MovieClip;
        public var t1:TextField;

        public function mcAreaList_title_270()
        {
            addFrameScript(0, this.frame1, 9, this.frame10);
        }

        internal function frame1():*
        {
            this.t1.mouseEnabled = false;
            this.bMinMax.a1.visible = false;
            this.bMinMax.a2.visible = true;
            stop();
        }

        internal function frame10():*
        {
            this.bMinMax.a1.visible = true;
            this.bMinMax.a2.visible = false;
            stop();
        }


    }
}//package spider_fla

