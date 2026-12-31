package aqworlds.requests;

import aqworlds.requests.events.achievement.*;
import aqworlds.requests.events.auction.*;
import aqworlds.requests.events.bank.*;
import aqworlds.requests.events.chat.*;
import aqworlds.requests.events.duel.*;
import aqworlds.requests.events.enhance.*;
import aqworlds.requests.events.friend.*;
import aqworlds.requests.events.guild.*;
import aqworlds.requests.events.house.*;
import aqworlds.requests.events.item.*;
import aqworlds.requests.events.loadouts.*;
import aqworlds.requests.events.map.*;
import aqworlds.requests.events.monster.*;
import aqworlds.requests.events.party.*;
import aqworlds.requests.events.player.*;
import aqworlds.requests.events.potion.*;
import aqworlds.requests.events.pvp.*;
import aqworlds.requests.events.quest.*;
import aqworlds.requests.events.redeem.*;
import aqworlds.requests.events.shop.*;
import aqworlds.requests.events.slots.*;
import aqworlds.requests.events.titles.LoadTitles;
import aqworlds.requests.events.titles.UpdateTitle;
import aqworlds.requests.events.trade.*;
import aqworlds.requests.events.war.*;
import aqworlds.requests.events.wear.*;
import aqworlds.requests.events.mail.MailRequests;

import java.util.HashMap;

public class RequestManage {

    public final HashMap<String, IRequest> Requests = new HashMap<>();

    public void RegisterRequests()
    {
        //<editor-fold defaultstate="collapsed" desc="Achievement">
        Requests.put("getAchievement", new GetAchievement());
        Requests.put("setAchievement", new SetAchievement());
        //</editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Auction">
        Requests.put("buyAuctionItem", new BuyAuctionItem());
        Requests.put("loadAuction", new LoadAuction());
        Requests.put("loadRetrieve", new LoadRetrieve());
        Requests.put("retrieveAuctionItem", new RetrieveAuctionItem());
        Requests.put("retrieveAuctionItems", new RetrieveAuctionItems());
        Requests.put("searchAuction", new SearchAuction());
        Requests.put("sellAuctionItem", new SellAuctionItem());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Bank">
        Requests.put("bankFromInv", new BankFromInventory());
        Requests.put("bankSwapInv", new BankSwapInventory());
        Requests.put("bankToInv", new BankToInventory());
        Requests.put("loadBank", new LoadBank());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Chat">
        Requests.put("cc", new CannedChat());
        Requests.put("em", new EmoteMessage());
        Requests.put("message", new Message());
        Requests.put("whisper", new Whisper());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Duel">
        Requests.put("da", new DuelAccept());
        Requests.put("dd", new DuelDecline());
        Requests.put("duel", new DuelInvite());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Enhancement">
        Requests.put("enhanceItemLocal", new EnhanceItemLocal());
        Requests.put("enhanceItemShop", new EnhanceItemShop());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Friend">
        Requests.put("addFriend", new AddFriend());
        Requests.put("declineFriend", new DeclineFriend());
        Requests.put("deleteFriend", new DeleteFriend());
        Requests.put("getfriendlist", new GetFriendList());
        Requests.put("requestFriend", new RequestFriend());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Guild">
        Requests.put("guild", new GuildCommand());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="House">
        Requests.put("house", new HouseJoin());
        Requests.put("housesave", new HouseSave());
        Requests.put("trap door", new TrapDoor());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Item">
        Requests.put("buyItem", new BuyItem());
        Requests.put("equipItem", new EquipItem());
        Requests.put("removeItem", new RemoveItem());
        Requests.put("sellItem", new SellItem());
        Requests.put("serverUseItem", new ServerUseItem());
        Requests.put("unequipItem", new UnequipItem());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="LoadOuts">
        Requests.put("addLoadout", new AddLoadOut());
        Requests.put("equipLoadout", new EquipLoadOut());
        Requests.put("removeLoadout", new RemoveLoadOut());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Map">
        Requests.put("getMapItem", new GetMapItem());
        Requests.put("moveToCell", new MoveToCell());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Monster">
        Requests.put("aggroMon", new AggroMonster());
        Requests.put("denyDrop", new DenyDrop());
        Requests.put("getDrop", new GetDrop());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Party">
        Requests.put("gp", new PartyCommand());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Player">
        Requests.put("gar", new Action());
        Requests.put("afk", new Afk());
        Requests.put("changeArmorColor", new ChangeArmorColor());
        Requests.put("changeColor", new ChangeColor());
        Requests.put("emotea", new EmoteAction());
        Requests.put("firstJoin", new FirstJoin());
        Requests.put("genderSwapa", new GenderSwap());
        Requests.put("hi", new Hi());
        Requests.put("saveStatPoints", new SaveStatPoints());
        Requests.put("ia", new Interaction());
        Requests.put("isModerator", new IsModerator());
        Requests.put("mv", new Move());
        Requests.put("restRequest", new Rest());
        Requests.put("resPlayerTimed", new RestoreTimed());
        Requests.put("retrieveInventory", new RetrieveInventory());
        Requests.put("retrieveUserData", new RetrieveUserData());
        Requests.put("retrieveUserDatas", new RetrieveUserDatas());
        Requests.put("cmd", new UserCommand());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Potion">
        Requests.put("geia", new GetPotionEffect());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Player vs Player">
        Requests.put("PVPQr", new PvpQueueRequest());
        Requests.put("PVPIr", new PvpInviteReply());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Quest">
        Requests.put("acceptQuest", new AcceptQuest());
        Requests.put("getQuests", new GetQuests());
        Requests.put("tryQuestComplete", new TryQuestComplete());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Redeem">
        Requests.put("redeemCode", new RedeemCode());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Shop">
        Requests.put("loadHairShop", new LoadHairshop());
        Requests.put("loadShop", new LoadShop());
        Requests.put("reloadShop", new LoadShop());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Slots">
        Requests.put("buyBagSlots", new BuyBagSlots());
        Requests.put("buyBankSlots", new BuyBankSlots());
        Requests.put("buyHouseSlots", new BuyHouseSlots());
        Requests.put("buyLoadoutSlots", new BuyLoadoutSlots());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Titles">
        Requests.put("loadTitles", new LoadTitles());
        Requests.put("updateTitle", new UpdateTitle());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Trade">
        Requests.put("loadOffer", new LoadOffer());
        Requests.put("tia", new TradeAccept());
        Requests.put("tradeCancel", new TradeCancel());
        Requests.put("tradeDeal", new TradeDeal());
        Requests.put("tid", new TradeDecline());
        Requests.put("tradeFromInv", new TradeFromInventory());
        Requests.put("tradeLock", new TradeLock());
        Requests.put("ti", new TradeRequest());
        Requests.put("tradeSwapInventory", new TradeSwapInventory());
        Requests.put("tradeToInv", new TradeToInventory());
        Requests.put("tradeUnlock", new TradeUnlock());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="War">
        Requests.put("loadWarVars", new LoadWarVars());
        Requests.put("mailList", new MailRequests.ListMail());
        Requests.put("mailRead", new MailRequests.ReadMail());
        Requests.put("mailBody", new MailRequests.GetMailBody());
        Requests.put("mailClaim", new MailRequests.ClaimMail());
        // </editor-fold>
        //<editor-fold defaultstate="collapsed" desc="Wear">
        Requests.put("wearItem", new WearItem());
        Requests.put("unwearItem", new UnwearItem());
        Requests.put("wearLoadout", new WearLoadOut());
        // </editor-fold>
    }

}
