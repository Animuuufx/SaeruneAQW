// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.mcFactions_cnt_401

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

    public dynamic class mcFactions_cnt_401 extends MovieClip 
    {

        public var aMask:MovieClip;
        public var bMask:MovieClip;
        public var bg:MovieClip;
        public var fList:MovieClip;
        public var scr:MovieClip;

        public function mcFactions_cnt_401()
        {
            addFrameScript(4, this.frame5, 9, this.frame10, 17, this.frame18);
        }

        internal function frame5():*
        {
            stop();
        }

        internal function frame10():*
        {
            MovieClip(parent).showFactionList();
        }

        internal function frame18():*
        {
            stop();
        }


    }
}//package spider_fla

