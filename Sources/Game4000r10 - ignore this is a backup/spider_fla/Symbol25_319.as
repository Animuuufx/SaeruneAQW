// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//spider_fla.Symbol25_319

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

    public dynamic class Symbol25_319 extends MovieClip 
    {

        public var buttons:Array;

        public function Symbol25_319()
        {
            addFrameScript(0, this.frame1);
        }

        internal function frame1():*
        {
            this.buttons = new Array({
                "txt":"Temp Inventory",
                "fct":"toggleTempInventory"
            }, {
                "txt":"Quests",
                "fct":"rootClass.world.toggleQuestLog"
            }, {"txt":"Quests"});
        }


    }
}//package spider_fla

