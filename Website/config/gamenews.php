<?php

/*
|--------------------------------------------------------------------------
| In-game news and menu configuration
|--------------------------------------------------------------------------
|
| News cards are loaded from the website's news_posts table.
| The GameMenu main categories and non-database destinations are configured
| here. Shops and Adventures are loaded dynamically from their database flags.
|
*/

return [
    'upholder' => [
        'enabled' => false,
        'img' => '',
    ],

    'game_menu' => [
        [
            'text' => 'Battleon',
            'strAction' => '/Join',
            'strString' => 'faroff',
            'strFrame' => 'Enter',
            'strPad' => 'Spawn',
            'ico' => 'crossedswords',
        ],
        [
            'text' => 'Shops',
            'strAction' => 'GotoAndPlay',
            'strFrame' => 'Shops',
            'ico' => 'bag',
        ],
        [
            'text' => 'PvP',
            'strAction' => 'GotoAndPlay',
            'strFrame' => 'PvP',
            'ico' => 'crossedswords',
        ],
        [
            'text' => 'Adventures',
            'strAction' => 'GotoAndPlay',
            'strFrame' => 'Adventures',
            'ico' => 'crossedswords',
        ],
        [
            'text' => 'News',
            'strAction' => 'News',
            'ico' => 'arrowleft',
        ],
    ],

    // Shops and Adventures are selected using shops.gameMenu and maps.gameMenu.
    'enhancements' => [],

    'pvp' => [
        [
            'text' => '1v1 Duel',
            'ico' => 'crossedswords',
            'strAction' => '/Join',
            'strString' => 'deadlock',
            'strFrame' => 'Enter',
            'strPad' => 'Spawn',
            'color' => 'yellow',
            'style' => 'multiline',
            'subheader' => [
                'text' => '1v1',
                'color' => 'white',
            ],
        ],
    ],
];
