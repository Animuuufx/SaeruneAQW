// Decompiled by AS3 Sorcerer 6.78
// www.buraks.com/as3sorcerer

//BankController

package 
{
    import flash.display.MovieClip;

    public class BankController 
    {

        private var bankModified:Boolean = true;
        private var rootClass:MovieClip;
        public var bankItems:Object;
        private var bankArr:Array = [];
        public var searchArr:Array = [];
        public var lastSearch:String = "";
        private var requestedTypes:Object = new Object();
        public var Count:int = 0;

        public function BankController()
        {
            this.rootClass = World.GameRoot;
            this.bankItems = new Object();
        }

        public function addItemsToBank(_arg_1:Array):void
        {
            var _local_2:Object;
            for each (_local_2 in _arg_1)
            {
                if (!InvCat.isClass(_local_2))
                {
                    this.bankItems[int(_local_2.ItemID)] = _local_2;
                };
            };
            this.bankModified = true;
        }

        public function addItem(_arg_1:Object):void
        {
            if (InvCat.isClass(_arg_1))
            {
                return;
            };
            this.bankItems[_arg_1.ItemID] = _arg_1;
        }

        public function isItemInBank(_arg_1:int):Boolean
        {
            return (!(this.bankItems[_arg_1] == null));
        }

        public function get items():Array
        {
            return ((this.searchArr.length == 0) ? this.BankArray : this.SearchArray);
        }

        public function get BankArray():Array
        {
            var _local_1:Number;
            var _local_2:Object;
            if (this.bankModified)
            {
                this.bankArr = [];
                _local_1 = new Date().getTime();
                for each (_local_2 in this.bankItems)
                {
                    if (_local_2.tPurchase != null)
                    {
                        _local_2.iHrs = ((_local_1 - _local_2.tPurchase) / ((1000 * 60) * 60));
                    };
                    this.bankArr.push(_local_2);
                };
                this.bankModified = false;
            };
            return (this.bankArr);
        }

        public function addRequestedTypes(_arg_1:Array):void
        {
            var _local_2:uint;
            while (_local_2 < _arg_1.length)
            {
                this.requestedTypes[String(_arg_1[_local_2])] = true;
                _local_2++;
            };
        }

        public function hasRequested(_arg_1:Array):Boolean
        {
            var _local_2:uint;
            while (_local_2 < _arg_1.length)
            {
                if (this.requestedTypes[_arg_1[_local_2]] == null)
                {
                    return (false);
                };
                _local_2++;
            };
            return (true);
        }

        public function bankToInv(_arg_1:int):Object
        {
            if (this.bankItems[_arg_1] == null)
            {
                return (null);
            };
            var _local_2:Object = this.bankItems[_arg_1];
            delete this.bankItems[_arg_1];
            this.bankModified = true;
            if (_local_2.bCoins == 0)
            {
                this.Count--;
            };
            var _local_3:String = this.lastSearch;
            this.resetSearch();
            this.search(_local_3);
            return (_local_2);
        }

        public function bankFromInv(_arg_1:int=-1):void
        {
            this.bankModified = true;
            var _local_2:String = this.lastSearch;
            this.resetSearch();
            this.search(_local_2);
        }

        public function getBankItem(_arg_1:int):Object
        {
            return (this.bankItems[_arg_1]);
        }

        public function idByCharItemID(_arg_1:int):int
        {
            var _local_2:Object;
            for each (_local_2 in this.bankItems)
            {
                if (int(_local_2.CharItemID) == _arg_1)
                {
                    return (int(_local_2.ItemID));
                };
            };
            return (0);
        }

        public function loadedFor(_arg_1:String):Boolean
        {
            return ((!(this.requestedTypes["All"] == null)) || (!(this.requestedTypes[_arg_1] == null)));
        }

        public function adjustQty(_arg_1:int, _arg_2:*, _arg_3:int):int
        {
            var _local_4:Object = this.bankItems[_arg_1];
            if (_local_4 == null)
            {
                return (-1);
            };
            var _local_5:int = ((_arg_2 != null) ? int(_arg_2) : (int(_local_4.iQty) + _arg_3));
            this.bankModified = true;
            if (_local_5 > 0)
            {
                _local_4.iQty = _local_5;
                return (_local_5);
            };
            _local_4.iQty = 0;
            delete this.bankItems[_arg_1];
            if (_local_4.bCoins == 0)
            {
                this.Count--;
            };
            var _local_6:String = this.lastSearch;
            this.resetSearch();
            this.search(_local_6);
            return (0);
        }

        public function resetSearch():void
        {
            this.lastSearch = "";
            this.searchArr = [];
        }

        public function get SearchArray():Array
        {
            return (this.searchArr);
        }

        public function search(_arg_1:String):void
        {
            var _local_2:Object;
            if (((!(this.rootClass.ui.mcPopup.currentLabel == "Bank")) && (!(this.rootClass.ui.mcPopup.currentLabel == "HouseBank"))))
            {
                return;
            };
            if (((!(this.lastSearch == _arg_1)) && (!(_arg_1 == ""))))
            {
                this.searchArr = [];
                this.lastSearch = _arg_1;
                for each (_local_2 in this.bankItems)
                {
                    if (((_local_2.sName.toLowerCase().indexOf(_arg_1) > -1) && ((this.rootClass.bankFiltersMC == null) || (this.rootClass.bankFiltersMC.onFilter(_local_2)))))
                    {
                        this.searchArr.push(_local_2);
                    };
                };
            };
            if (_arg_1 == "")
            {
                this.searchArr = [];
                this.lastSearch = "";
            };
            if (this.rootClass.bankFiltersMC != null)
            {
                this.rootClass.bankFiltersMC.dispatch();
            };
        }


    }
}//package 

