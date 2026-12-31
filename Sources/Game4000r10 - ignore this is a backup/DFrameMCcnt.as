// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//DFrameMCcnt

package 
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

    public dynamic class DFrameMCcnt extends MovieClip 
    {

        public var bg:MovieClip;
        public var fadedAC:mcFadedAC;
        public var fx1:MovieClip;
        public var icon:MovieClip;
        public var strName:TextField;
        public var strQ:TextField;
        public var strRate:TextField;
        public var strType:TextField;

        public function DFrameMCcnt()
        {
            addFrameScript(0, this.frame1);
        }

        internal function frame1():*
        {
            if (this.strRate.text == "vendor trash")
            {
                this.strRate.visible = false;
            };
        }


    }
}//package 

