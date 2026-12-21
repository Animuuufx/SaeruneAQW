// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//liteAssets.draw.invSearch

package liteAssets.draw
{
    import flash.display.MovieClip;
    import flash.text.TextField;
    import flash.events.KeyboardEvent;
    import flash.display.*;
    import flash.geom.*;
    import flash.events.*;
    import flash.text.*;
    import flash.net.*;
    import flash.utils.*;

    public class invSearch extends MovieClip 
    {

        public var txtSearch:TextField;
        internal var rootClass:MovieClip;
        private var _searchLower:String = "";

        public function invSearch(_arg_1:MovieClip)
        {
            this.rootClass = _arg_1;
            this.txtSearch.addEventListener(KeyboardEvent.KEY_DOWN, this.onInvSearch, false, 0, true);
        }

        public function onFilter(_arg_1:*, _arg_2:int, _arg_3:Array):Boolean
        {
            return (_arg_1.sName.toLowerCase().indexOf(this._searchLower) > -1);
        }

        public function apply():void
        {
            this._searchLower = this.txtSearch.text.toLowerCase();
            if (this.rootClass.ui.mcPopup.currentLabel == "Inventory")
            {
                this.rootClass.world.myAvatar.filtered_list = ((this.txtSearch.text != "") ? this.rootClass.world.myAvatar.items.filter(this.onFilter) : null);
                MovieClip(this.rootClass.ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshInv"});
            }
            else
            {
                if (this.rootClass.ui.mcPopup.currentLabel == "HouseInventory")
                {
                    this.rootClass.world.myAvatar.filtered_list = ((this.txtSearch.text != "") ? this.rootClass.world.myAvatar.houseitems.filter(this.onFilter) : null);
                    MovieClip(this.rootClass.ui.mcPopup.getChildByName("mcInventory")).update({"eventType":"refreshInv"});
                }
                else
                {
                    if (this.rootClass.ui.mcPopup.currentLabel == "Bank")
                    {
                        this.rootClass.world.myAvatar.filtered_list = ((this.txtSearch.text != "") ? this.rootClass.world.myAvatar.items.filter(this.onFilter) : null);
                        MovieClip(this.rootClass.ui.mcPopup.getChildByName("mcBank")).update({"eventType":"refreshInv"});
                    }
                    else
                    {
                        if (this.rootClass.ui.mcPopup.currentLabel == "HouseBank")
                        {
                            this.rootClass.world.myAvatar.filtered_list = ((this.txtSearch.text != "") ? this.rootClass.world.myAvatar.houseitems.filter(this.onFilter) : null);
                            MovieClip(this.rootClass.ui.mcPopup.getChildByName("mcBank")).update({"eventType":"refreshInv"});
                        };
                    };
                };
            };
        }

        internal function onInvSearch(_arg_1:KeyboardEvent):void
        {
            if (_arg_1.charCode == 13)
            {
                this.apply();
            };
        }

        public function reset():void
        {
            this.rootClass.world.myAvatar.filtered_list = null;
        }

        public function dispose():void
        {
            this.txtSearch.removeEventListener(KeyboardEvent.KEY_DOWN, this.onInvSearch);
            this.rootClass = null;
        }


    }
}//package liteAssets.draw

