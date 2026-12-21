// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//types.MapBitmapItem

package types
{
    import flash.display.DisplayObject;
    import flash.display.Bitmap;
    import flash.display.BitmapData;

    public class MapBitmapItem 
    {

        public var child:DisplayObject;
        public var x:Number;
        public var bmDO:Bitmap;
        public var bmd:BitmapData;
        public var bm:Bitmap;

        public function MapBitmapItem()
        {
            this.child = null;
            this.x = 0;
            this.bmDO = null;
            this.bmd = null;
            this.bm = null;
        }

    }
}//package types

