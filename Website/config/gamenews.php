<?php

/*
|--------------------------------------------------------------------------
| In-game news and menu configuration
|--------------------------------------------------------------------------
|
| News cards are loaded from the website's news_posts table. Menu destinations
| below deliberately use only map and shop IDs present in the current seed
| database. Add entries here as new maps and shops are created.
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

    // Shops and Adventures are selected dynamically using shops.gameMenu and maps.gameMenu.
    // No enhancement vendor shops are configured in the current game database.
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

        [
            'text' => 'Newbie Village',
            'ico' => 'crossedswords',
            'strAction' => '/Join',
            'strString' => 'newbie',
            'strFrame' => 'Enter',
            'strPad' => 'Spawn',
        ],
    ],
];
