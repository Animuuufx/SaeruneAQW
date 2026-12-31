// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.mcIterator_137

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

    public dynamic class mcIterator_137 extends MovieClip 
    {

        public var bg:MovieClip;
        public var bgfx:MovieClip;
        public var cheats:MovieClip;
        public var cmd:MovieClip;
        public var eventStack:MovieClip;
        public var serverStack:MovieClip;
        public var iClass:IteratorMC;

        public function mcIterator_137()
        {
            addFrameScript(0, this.frame1);
        }

        internal function frame1():*
        {
            this.iClass = new IteratorMC();
            this.iClass.init(MovieClip(this.parent.parent), this, Game.objLogin);
        }


    }
}//package spider_fla

