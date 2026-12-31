// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//mcAreaList

package 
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

    public dynamic class mcAreaList extends MovieClip 
    {

        public var cnt:MovieClip;
        public var cntMask:MovieClip;
        public var title:MovieClip;

        public function mcAreaList()
        {
            addFrameScript(0, this.frame1, 1, this.frame2, 4, this.frame5, 19, this.frame20, 24, this.frame25);
        }

        internal function frame1():*
        {
            this.title.gotoAndStop(1);
        }

        internal function frame2():*
        {
            stop();
        }

        internal function frame5():*
        {
            this.title.gotoAndPlay("in");
            MovieClip(Game.root).areaListGet();
        }

        internal function frame20():*
        {
            stop();
        }

        internal function frame25():*
        {
            this.title.gotoAndPlay("out");
        }


    }
}//package 

