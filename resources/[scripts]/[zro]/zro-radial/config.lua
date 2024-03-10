Config = {}

Config.EnableExtraMenu = true
Config.Fliptime = 15000

Config.MenuItems = {
    [1] = {
        id = 'citizen',
        title = 'Player',
        icon = 'user',
        items = {
            {
                id = 'walking-style2',
                title = 'Walking Styles',
                icon = 'walking',
                items = {
                    {
                        id = 'walk1',
                        title = 'Arrogant',
                        icon = 'meh-rolling-eyes',
                        type = 'client',
                        event = 'qb-walkstyles:arrogant',
                        shouldClose = true,
                    },
                    {
                        id = 'walk2',
                        title = 'Casual',
                        icon = 'meh-blank',
                        type = 'client',
                        event = 'qb-walkstyles:casual',
                        shouldClose = true,
                    },
                    {
                        id = 'walk3',
                        title = 'Casual 2',
                        icon = 'meh-blank',
                        type = 'client',
                        event = 'qb-walkstyles:casual2',
                        shouldClose = true,
                    },
                    {
                        id = 'walk4',
                        title = 'Casual 3',
                        icon = 'meh-blank',
                        type = 'client',
                        event = 'qb-walkstyles:casual3',
                        shouldClose = true,
                    },
                    {
                        id = 'walk5',
                        title = 'Casual 4',
                        icon = 'meh-blank',
                        type = 'client',
                        event = 'qb-walkstyles:casual4',
                        shouldClose = true,
                    },
                    {
                        id = 'walk6',
                        title = 'Casual 5',
                        icon = 'meh-blank',
                        type = 'client',
                        event = 'qb-walkstyles:casual5',
                        shouldClose = true,
                    },
                    {
                        id = 'walk7',
                        title = 'Casual 6',
                        icon = 'meh-blank',
                        type = 'client',
                        event = 'qb-walkstyles:casual6',
                        shouldClose = true,
                    },
                    {
                        id = 'walk8',
                        title = 'Confident',
                        icon = 'grin-wink',
                        type = 'client',
                        event = 'qb-walkstyles:confident',
                        shouldClose = true,
                    },
                    {
                        id = 'walking-style3',
                        title = 'More...',
                        icon = 'ellipsis-h',
                        items = {
                            {
                                id = 'walk9',
                                title = 'Business',
                                icon = 'briefcase',
                                type = 'client',
                                event = 'qb-walkstyles:business',
                                shouldClose = true,
                            },
                            {
                                id = 'walk10',
                                title = 'Business 2',
                                icon = 'briefcase',
                                type = 'client',
                                event = 'qb-walkstyles:business2',
                                shouldClose = true,
                            },
                            {
                                id = 'walk11',
                                title = 'Business 3',
                                icon = 'briefcase',
                                type = 'client',
                                event = 'qb-walkstyles:business3',
                                shouldClose = true,
                            },
                            {
                                id = 'walk12',
                                title = 'Femme',
                                icon = 'female',
                                type = 'client',
                                event = 'qb-walkstyles:femme',
                                shouldClose = true,
                            },
                            {
                                id = 'walk13',
                                title = 'Flee',
                                icon = 'ghost',
                                type = 'client',
                                event = 'qb-walkstyles:flee',
                                shouldClose = true,
                            },
                            {
                                id = 'walk14',
                                title = 'Gangster',
                                icon = 'dollar-sign',
                                type = 'client',
                                event = 'qb-walkstyles:gangster',
                                shouldClose = true,
                            },
                            {
                                id = 'walk15',
                                title = 'Gangster 2',
                                icon = 'dollar-sign',
                                type = 'client',
                                event = 'qb-walkstyles:gangster2',
                                shouldClose = true,
                            },
                            {
                                id = 'walk16',
                                title = 'Gangster 3',
                                icon = 'dollar-sign',
                                type = 'client',
                                event = 'qb-walkstyles:gangster3',
                                shouldClose = true,
                            },
                            {
                                id = 'walking-style4',
                                title = 'More...',
                                icon = 'ellipsis-h',
                                items = {
                                    {
                                        id = 'walk17',
                                        title = 'Gangster 4',
                                        icon = 'dollar-sign',
                                        type = 'client',
                                        event = 'qb-walkstyles:gangster4',
                                        shouldClose = true,
                                    },
                                    {
                                        id = 'walk18',
                                        title = 'Gangster 5',
                                        icon = 'dollar-sign',
                                        type = 'client',
                                        event = 'qb-walkstyles:gangster5',
                                        shouldClose = true,
                                    },
                                    {
                                        id = 'walk19',
                                        title = 'Heels',
                                        icon = 'female',
                                        type = 'client',
                                        event = 'qb-walkstyles:heels',
                                        shouldClose = true,
                                    },
                                    {
                                        id = 'walk20',
                                        title = 'Heels 2',
                                        icon = 'female',
                                        type = 'client',
                                        event = 'qb-walkstyles:heels2',
                                        shouldClose = true,
                                    },
                                    {
                                        id = 'walk21',
                                        title = 'Hiking',
                                        icon = 'hiking',
                                        type = 'client',
                                        event = 'qb-walkstyles:hiking',
                                        shouldClose = true,
                                    },
                                    {
                                        id = 'walk22',
                                        title = 'Quick',
                                        icon = 'running',
                                        type = 'client',
                                        event = 'qb-walkstyles:quick',
                                        shouldClose = true,
                                    },
                                    {
                                        id = 'walk23',
                                        title = 'Wide',
                                        icon = 'arrows-alt-h',
                                        type = 'client',
                                        event = 'qb-walkstyles:wide',
                                        shouldClose = true,
                                    },
                                    {
                                        id = 'walk24',
                                        title = 'Scared',
                                        icon = 'grimace',
                                        type = 'client',
                                        event = 'qb-walkstyles:scared',
                                        shouldClose = true,
                                    },
                                    {
                                        id = 'walking-style6',
                                        title = 'More...',
                                        icon = 'ellipsis-h',
                                        items = {
                                            {
                                                id = 'walk25',
                                                title = 'Brave',
                                                icon = 'wolf-pack-battalion',
                                                type = 'client',
                                                event = 'qb-walkstyles:brave',
                                                shouldClose = true,
                                            },
                                            {
                                                id = 'walk26',
                                                title = 'Tipsy',
                                                icon = 'beer',
                                                type = 'client',
                                                event = 'qb-walkstyles:tipsy',
                                                shouldClose = true,
                                            },
                                            {
                                                id = 'walk27',
                                                title = 'Injured',
                                                icon = 'crutch',
                                                type = 'client',
                                                event = 'qb-walkstyles:injured',
                                                shouldClose = true,
                                            },
                                            {
                                                id = 'walk28',
                                                title = 'Tough',
                                                icon = 'dumbbell',
                                                type = 'client',
                                                event = 'qb-walkstyles:tough',
                                                shouldClose = true,
                                            },
                                            {
                                                id = 'walk29',
                                                title = 'Sassy',
                                                icon = 'kiss',
                                                type = 'client',
                                                event = 'qb-walkstyles:sassy',
                                                shouldClose = true,
                                            },
                                            {
                                                id = 'walk30',
                                                title = 'Sad',
                                                icon = 'frown',
                                                type = 'client',
                                                event = 'qb-walkstyles:sad',
                                                shouldClose = true,
                                            },
                                            {
                                                id = 'walk31',
                                                title = 'Posh',
                                                icon = 'crown',
                                                type = 'client',
                                                event = 'qb-walkstyles:posh',
                                                shouldClose = true,
                                            },
                                            {
                                                id = 'walk32',
                                                title = 'Alien',
                                                icon = 'reddit-alien',
                                                type = 'client',
                                                event = 'qb-walkstyles:alien',
                                                shouldClose = true,
                                            },
                                            {
                                                id = 'walking-style8',
                                                title = 'More...',
                                                icon = 'ellipsis-h',
                                                items = {
                                                    {
                                                        id = 'walk33',
                                                        title = 'Non Chalant',
                                                        icon = 'meh',
                                                        type = 'client',
                                                        event = 'qb-walkstyles:nonchalant',
                                                        shouldClose = true,
                                                    },
                                                    {
                                                        id = 'walk34',
                                                        title = 'Hobo',
                                                        icon = 'dumpster',
                                                        type = 'client',
                                                        event = 'qb-walkstyles:hobo',
                                                        shouldClose = true,
                                                    },
                                                    {
                                                        id = 'walk35',
                                                        title = 'Money',
                                                        icon = 'money-bill-alt',
                                                        type = 'client',
                                                        event = 'qb-walkstyles:money',
                                                        shouldClose = true,
                                                    },
                                                    {
                                                        id = 'walk36',
                                                        title = 'Swagger',
                                                        icon = 'blind',
                                                        type = 'client',
                                                        event = 'qb-walkstyles:swagger',
                                                        shouldClose = true,
                                                    },
                                                    {
                                                        id = 'walk37',
                                                        title = 'Shady',
                                                        icon = 'user-ninja',
                                                        type = 'client',
                                                        event = 'qb-walkstyles:shady',
                                                        shouldClose = true,
                                                    },
                                                    {
                                                        id = 'walk38',
                                                        title = 'Man Eater',
                                                        icon = 'grin-tongue-wink',
                                                        type = 'client',
                                                        event = 'qb-walkstyles:maneater',
                                                        shouldClose = true,
                                                  },
                                                    {
                                                        id = 'walk39',
                                                        title = 'ChiChi',
                                                        icon = 'yin-yang',
                                                        type = 'client',
                                                        event = 'qb-walkstyles:chichi',
                                                        shouldClose = true,
                                                    },
                                                    {
                                                        id = 'walk40',
                                                        title = 'Default',
                                                        icon = 'meh',
                                                        type = 'client',
                                                        event = 'qb-walkstyles:default',
                                                        shouldClose = true,
                                                    },
                                                    {
                                                        id = 'walk41',
                                                        title = 'Walking Styles Menu',
                                                        icon = 'walking',
                                                        type = 'client',
                                                        event = 'qb-walkstyles:openmenu',
                                                        shouldClose = true,
                                                    },
                                                }
                                            },
                                        }
                                    },
                                }
                            },
                        }
                    }
                }
            }, 
            {
                id = 'givenum',
                title = 'Give Contact Details',
                icon = 'address-book',
                type = 'client',
                event = 'qb-phone:client:GiveContactDetails',
                shouldClose = true
            },
            
            -- {
            --     id = 'getintrunk',
            --     title = 'Get In Trunk',
            --     icon = 'car',
            --     type = 'client',
            --     event = 'qb-trunk:client:GetIn',
            --     shouldClose = true
            -- },
            
            {
                id = 'cornerselling',
                title = 'Corner Selling',
                icon = 'cannabis',
                type = 'client',
                event = 'qb-drugs:client:cornerselling',
                shouldClose = true
            }, 
    
            {
                id = 'interactions',
                title = 'Interaction',
                icon = 'exclamation-triangle',
                items = {
                    -- {
                    --     id = 'handcuff',
                    --     title = 'Cuff',
                    --     icon = 'user-lock',
                    --     type = 'client',
                    --     event = 'police:client:CuffPlayerSoft',
                    --     shouldClose = true
                    -- }, 
                    
                    {
                        id = 'playerinvehicle',
                        title = 'Put In Vehicle',
                        icon = 'car-side',
                        type = 'client',
                        event = 'police:client:PutPlayerInVehicle',
                        shouldClose = true
                    }, 
                    
                    {
                        id = 'playeroutvehicle',
                        title = 'Take Out Of Vehicle',
                        icon = 'car-side',
                        type = 'client',
                        event = 'police:client:SetPlayerOutVehicle',
                        shouldClose = true
                    },
                    
                    -- {
                    --     id = 'stealplayer',
                    --     title = 'Rob',
                    --     icon = 'mask',
                    --     type = 'client',
                    --     event = 'police:client:RobPlayer',
                    --     shouldClose = true
                    -- },
                    
                    {
                        id = 'escort',
                        title = 'Carry',
                        icon = 'user',
                        type = 'client',
                        event = 'police:client:KidnapPlayer',
                        shouldClose = true
                    },
                    
                    -- {
                    --     id = 'escort2',
                    --     title = 'Escort',
                    --     icon = 'user-group',
                    --     type = 'client',
                    --     event = 'police:client:EscortPlayer',
                    --     shouldClose = true
                    -- }
                    
                    -- {
                    --     id = 'escort554',
                    --     title = 'Hostage',
                    --     icon = 'child',
                    --     type = 'client',
                    --     event = 'A5:Client:TakeHostage',
                    --     shouldClose = true
                    -- }
                }
            }
        }
    },
    [2] = {
        id = 'general',
        title = 'General',
        icon = 'clipboard-list',
        items = {
            {
                id = 'clothesmenu',
                title = 'Clothing',
                icon = 'tshirt',
                items = {
                    {
                        id = 'Hair',
                        title = 'Hair',
                        icon = 'user',
                        type = 'client',
                        event = 'zro-radial:ToggleClothing',
                        shouldClose = true
                    }, {
                        id = 'Ear',
                        title = 'Ear Piece',
                        icon = 'ear-deaf',
                        type = 'client',
                        event = 'zro-radial:ToggleProps',
                        shouldClose = true
                    }, {
                        id = 'Neck',
                        title = 'Neck',
                        icon = 'user-tie',
                        type = 'client',
                        event = 'zro-radial:ToggleClothing',
                        shouldClose = true
                    }, {
                        id = 'Top',
                        title = 'Top',
                        icon = 'shirt',
                        type = 'client',
                        event = 'zro-radial:ToggleClothing',
                        shouldClose = true
                    }, {
                        id = 'Shirt',
                        title = 'Shirt',
                        icon = 'shirt',
                        type = 'client',
                        event = 'zro-radial:ToggleClothing',
                        shouldClose = true
                    }, {
                        id = 'Pants',
                        title = 'Pants',
                        icon = 'user',
                        type = 'client',
                        event = 'zro-radial:ToggleClothing',
                        shouldClose = true
                    }, {
                        id = 'Shoes',
                        title = 'Shoes',
                        icon = 'shoe-prints',
                        type = 'client',
                        event = 'zro-radial:ToggleClothing',
                        shouldClose = true
                    }, {
                        id = 'meer',
                        title = 'Extras',
                        icon = 'plus',
                        items = {
                            {
                                id = 'Hat',
                                title = 'Hat',
                                icon = 'hat-cowboy-side',
                                type = 'client',
                                event = 'zro-radial:ToggleProps',
                                shouldClose = true
                            }, {
                                id = 'Glasses',
                                title = 'Glasses',
                                icon = 'glasses',
                                type = 'client',
                                event = 'zro-radial:ToggleProps',
                                shouldClose = true
                            }, {
                                id = 'Visor',
                                title = 'Visor',
                                icon = 'hat-cowboy-side',
                                type = 'client',
                                event = 'zro-radial:ToggleProps',
                                shouldClose = true
                            }, {
                                id = 'Mask',
                                title = 'Mask',
                                icon = 'theater-masks',
                                type = 'client',
                                event = 'zro-radial:ToggleClothing',
                                shouldClose = true
                            }, {
                                id = 'Vest',
                                title = 'Vest',
                                icon = 'vest',
                                type = 'client',
                                event = 'zro-radial:ToggleClothing',
                                shouldClose = true
                            }, {
                                id = 'Bag',
                                title = 'Bag',
                                icon = 'shopping-bag',
                                type = 'client',
                                event = 'zro-radial:ToggleClothing',
                                shouldClose = true
                            }, {
                                id = 'Bracelet',
                                title = 'Bracelet',
                                icon = 'user',
                                type = 'client',
                                event = 'zro-radial:ToggleProps',
                                shouldClose = true
                            }, {
                                id = 'Watch',
                                title = 'Watch',
                                icon = 'stopwatch',
                                type = 'client',
                                event = 'zro-radial:ToggleProps',
                                shouldClose = true
                            }, {
                                id = 'Gloves',
                                title = 'Gloves',
                                icon = 'mitten',
                                type = 'client',
                                event = 'zro-radial:ToggleClothing',
                                shouldClose = true
                            }
                        }
                    }
                }
            }
        }
    },
}

Config.VehicleDoors = {
    id = 'vehicledoors',
    title = 'Vehicle Doors',
    icon = 'car-side',
    items = {
        {
            id = 'door0',
            title = 'Drivers door',
            icon = 'car-side',
            type = 'client',
            event = 'zro-radial:client:openDoor',
            shouldClose = false
        }, {
            id = 'door4',
            title = 'Hood',
            icon = 'car',
            type = 'client',
            event = 'zro-radial:client:openDoor',
            shouldClose = false
        }, {
            id = 'door1',
            title = 'Passengers door',
            icon = 'car-side',
            type = 'client',
            event = 'zro-radial:client:openDoor',
            shouldClose = false
        }, {
            id = 'door3',
            title = 'Right rear',
            icon = 'car-side',
            type = 'client',
            event = 'zro-radial:client:openDoor',
            shouldClose = false
        }, {
            id = 'door5',
            title = 'Trunk',
            icon = 'car',
            type = 'client',
            event = 'zro-radial:client:openDoor',
            shouldClose = false
        }, {
            id = 'door2',
            title = 'Left rear',
            icon = 'car-side',
            type = 'client',
            event = 'zro-radial:client:openDoor',
            shouldClose = false
        }
    }
}

Config.VehicleSeats = {
    id = 'vehicleseats',
    title = 'Vehicle Seats',
    icon = 'chair',
    items = {}
}

Config.JobInteractions = {
    ["ambulance"] = {
        {
            id = 'statuscheck',
            title = 'Check Health Status',
            icon = 'heart-pulse',
            type = 'client',
            event = 'hospital:client:CheckStatus',
            shouldClose = true
        },{
            id = 'revivep',
            title = 'Revive',
            icon = 'user-doctor',
            type = 'client',
            event = 'hospital:client:RevivePlayer',
            shouldClose = true
        },{
            id = 'treatwounds',
            title = 'Heal wounds',
            icon = 'bandage',
            type = 'client',
            event = 'hospital:client:TreatWounds',
            shouldClose = true
        }, {
            id = 'emergencybutton2',
            title = 'Emergency button',
            icon = 'bell',
            type = 'client',
            event = 'police:client:SendPoliceEmergencyAlert',
            shouldClose = true
        }, {
            id = 'escort',
            title = 'Escort',
            icon = 'user-group',
            type = 'client',
            event = 'police:client:EscortPlayer',
            shouldClose = true
        }, {
            id = 'stretcheroptions',
            title = 'Stretcher',
            icon = 'bed-pulse',
            items = {
                {
                    id = 'spawnstretcher',
                    title = 'Spawn Stretcher',
                    icon = 'plus',
                    type = 'client',
                    event = 'zro-radial:client:TakeStretcher',
                    shouldClose = false
                }, {
                    id = 'despawnstretcher',
                    title = 'Remove Stretcher',
                    icon = 'minus',
                    type = 'client',
                    event = 'zro-radial:client:RemoveStretcher',
                    shouldClose = false
                }
            }
        }
    },
    ["police"] = {
        
        {
            id = 'emergencybutton1',
            title = 'Emergency button',
            icon = 'bell',
            type = 'client',
            event = 'ps-dispatch:client:officerkindadown',
            shouldClose = true
        },
        {
            id = 'radioactions',
            title = 'Radio Channels',
            icon = 'headset',
            items =
            {
                {
                    id = 'joinradio1',
                    title = 'Police Main',
                    icon = '1',
                    type = 'client',
                    event = 'zro-radio:client:JoinRadioChannel1',
                    shouldClose = true
                },
                {
                    id = 'joinradio2',
                    title = 'PD Tac 1',
                    icon = '2',
                    type = 'client',
                    event = 'zro-radio:client:JoinRadioChannel2',
                    shouldClose = true
                },
                {
                    id = 'joinradio3',
                    title = 'PD Tac 2',
                    icon = '3',
                    type = 'client',
                    event = 'zro-radio:client:JoinRadioChannel3',
                    shouldClose = true
                },
                {
                    id = 'joinradio4',
                    title = 'PD Tac 3',
                    icon = '4',
                    type = 'client',
                    event = 'zro-radio:client:JoinRadioChannel4',
                    shouldClose = true
                },
                {
                    id = 'joinradio5',
                    title = 'PD Tac 4',
                    icon = '5',
                    type = 'client',
                    event = 'zro-radio:client:JoinRadioChannel5',
                    shouldClose = true
                },
                {
                    id = 'joinradio6',
                    title = 'DoC',
                    icon = '6',
                    type = 'client',
                    event = 'zro-radio:client:JoinRadioChannel6',
                    shouldClose = true
                },
                {
                    id = 'joinradio7',
                    title = 'Fire/EMS',
                    icon = '7',
                    type = 'client',
                    event = 'zro-radio:client:JoinRadioChannel7',
                    shouldClose = true
                },
                
            }
        },
        
        {
            id = 'arrestactions',
            title = 'Arrest Actions',
            icon = 'handcuffs',
            items =
            {
                {
                    id = 'handcuff',
                    title = 'Cuff',
                    icon = 'user-lock',
                    type = 'client',
                    event = 'police:client:CuffPlayerSoft',
                    shouldClose = true
                },
                {
                    id = 'handcuff',
                    title = 'Cuff & Shackle',
                    icon = 'shoe-prints',
                    type = 'client',
                    event = 'police:client:CuffPlayer',
                    shouldClose = true
                }, {
                    id = 'playerinvehicle',
                    title = 'Put In Vehicle',
                    icon = 'car-side',
                    type = 'client',
                    event = 'police:client:PutPlayerInVehicle',
                    shouldClose = true
                }, {
                    id = 'playeroutvehicle',
                    title = 'Take Out Of Vehicle',
                    icon = 'car-side',
                    type = 'client',
                    event = 'police:client:SetPlayerOutVehicle',
                    shouldClose = true
                },
                
                {
                    id = 'escort',
                    title = 'Escort',
                    icon = 'user-friends',
                    type = 'client',
                    event = 'police:client:EscortPlayer',
                    shouldClose = true
                }, {
                    id = 'searchplayer',
                    title = 'Search',
                    icon = 'search',
                    type = 'client',
                    event = 'police:client:SearchPlayer',
                    shouldClose = true
                },
            }
        },
        {
            id = 'inmatesentencing',
            title = 'Inmate Sentencing',
            icon = 'building-shield',
            items =
            {
                {
                    id = 'jailplayer',
                    title = 'Jail',
                    icon = 'user-lock',
                    type = 'client',
                    event = 'police:client:JailPlayer',
                    shouldClose = true
                },
                {
                    id = 'comserv',
                    title = 'Comm Service',
                    icon = 'user-lock',
                    type = 'client',
                    event = 'qb-communityservice:client:opencomserv',
                    shouldClose = true
                },
            }
        },
            {
                id = 'policefieldactions',
                title = 'Field Actions',
                icon = 'tasks',
                items =
                {
                    {
                        id = 'statuscheck',
                        title = 'Check Health Status',
                        icon = 'heartbeat',
                        type = 'client',
                        event = 'hospital:client:CheckStatus',
                        shouldClose = true
                    }, {
                        id = 'checkstatus',
                        title = 'Check GSR Status',
                        icon = 'gun',
                        type = 'client',
                        event = 'police:client:CheckStatus',
                        shouldClose = true
                    }, {
                        id = 'resethouse',
                        title = 'Reset house lock',
                        icon = 'key',
                        type = 'client',
                        event = 'qb-houses:client:ResetHouse',
                        shouldClose = true
                    },
                    {
                        id = 'toggleduty',
                        title = 'Clock In/Out',
                        icon = 'business-time',
                        type = 'client',
                        event = 'zro-police:ToggleDuty',
                        shouldClose = true
                    },
                },
            },
            {
                id = 'policevehicletasks',
                title = 'DMV Tasks',
                icon = 'tasks',
                items =
                {
                    {
                        id = 'checkvehstatus',
                        title = 'Check Tune Status',
                        icon = 'info-circle',
                        type = 'client',
                        event = 'qb-tunerchip:client:TuneStatus',
                        shouldClose = true
                    },
                    {
                        id = 'checkvin',
                        title = 'Search For VIN',
                        icon = 'info-circle',
                        type = 'client',
                        event = 'jl-carboost:client:checkvin',
                        shouldClose = true
                    }, 
                    {
                        id = 'takedriverlicense',
                        title = 'Revoke Drivers License',
                        icon = 'id-card',
                        type = 'client',
                        event = 'police:client:SeizeDriverLicense',
                        shouldClose = true
                    },
                    {
                        id = 'impoundvehicle',
                        title = 'PD Impound Vehicle',
                        icon = 'car-burst',
                        type = 'client',
                        event = 'police:client:ImpoundVehicleRadialFull',
                        shouldClose = true
                    },
                    {
                        id = 'sendtodepot',
                        title = 'Send Vehicle To Depot',
                        icon = 'square-parking',
                        type = 'client',
                        event = 'police:client:ImpoundVehicleRadial',
                        shouldClose = true
                    },
                    
                }
        }, 
        {
            id = 'policeobjects',
            title = 'Objects',
            icon = 'road',
            items = {
                {
                    id = 'spawnpion',
                    title = 'Cone',
                    icon = 'exclamation-triangle',
                    type = 'client',
                    event = 'police:client:spawnCone',
                    shouldClose = false
                }, {
                    id = 'spawnhek',
                    title = 'Gate',
                    icon = 'torii-gate',
                    type = 'client',
                    event = 'police:client:spawnBarrier',
                    shouldClose = false
                }, {
                    id = 'spawnschotten',
                    title = 'Speed Limit Sign',
                    icon = 'sign',
                    type = 'client',
                    event = 'police:client:spawnRoadSign',
                    shouldClose = false
                }, {
                    id = 'spawntent',
                    title = 'Tent',
                    icon = 'campground',
                    type = 'client',
                    event = 'police:client:spawnTent',
                    shouldClose = false
                }, {
                    id = 'spawnverlichting',
                    title = 'Lighting',
                    icon = 'lightbulb',
                    type = 'client',
                    event = 'police:client:spawnLight',
                    shouldClose = false
                },
                -- {
                --     id = 'spikestrip',
                --     title = 'Spike Strips',
                --     icon = 'caret-up',
                --     type = 'client',
                --     event = 'police:client:SpawnSpikeStrip',
                --     shouldClose = false
                -- }, 
                {
                    id = 'deleteobject',
                    title = 'Remove object',
                    icon = 'trash',
                    type = 'client',
                    event = 'police:client:deleteObject',
                    shouldClose = false
                }
            }
        }
    },
}

Config.TrunkClasses = {
    [0] = {allowed = true, x = 0.0, y = -1.5, z = 0.0}, -- Coupes
    [1] = {allowed = true, x = 0.0, y = -2.0, z = 0.0}, -- Sedans
    [2] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- SUVs
    [3] = {allowed = true, x = 0.0, y = -1.5, z = 0.0}, -- Coupes
    [4] = {allowed = true, x = 0.0, y = -2.0, z = 0.0}, -- Muscle
    [5] = {allowed = true, x = 0.0, y = -2.0, z = 0.0}, -- Sports Classics
    [6] = {allowed = true, x = 0.0, y = -2.0, z = 0.0}, -- Sports
    [7] = {allowed = true, x = 0.0, y = -2.0, z = 0.0}, -- Super
    [8] = {allowed = false, x = 0.0, y = -1.0, z = 0.25}, -- Motorcycles
    [9] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Off-road
    [10] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Industrial
    [11] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Utility
    [12] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Vans
    [13] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Cycles
    [14] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Boats
    [15] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Helicopters
    [16] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Planes
    [17] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Service
    [18] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Emergency
    [19] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Military
    [20] = {allowed = true, x = 0.0, y = -1.0, z = 0.25}, -- Commercial
    [21] = {allowed = true, x = 0.0, y = -1.0, z = 0.25} -- Trains
}

Config.ExtrasEnabled = true

Config.Commands = {
    ["top"] = {
        Func = function() ToggleClothing("Top") end,
        Sprite = "top",
        Desc = "Take your shirt off/on",
        Button = 1,
        Name = "Torso"
    },
    ["gloves"] = {
        Func = function() ToggleClothing("gloves") end,
        Sprite = "gloves",
        Desc = "Take your gloves off/on",
        Button = 2,
        Name = "Gloves"
    },
    ["visor"] = {
        Func = function() ToggleProps("visor") end,
        Sprite = "visor",
        Desc = "Toggle hat variation",
        Button = 3,
        Name = "Visor"
    },
    ["bag"] = {
        Func = function() ToggleClothing("Bag") end,
        Sprite = "bag",
        Desc = "Opens or closes your bag",
        Button = 8,
        Name = "Bag"
    },
    ["shoes"] = {
        Func = function() ToggleClothing("Shoes") end,
        Sprite = "shoes",
        Desc = "Take your shoes off/on",
        Button = 5,
        Name = "Shoes"
    },
    ["vest"] = {
        Func = function() ToggleClothing("Vest") end,
        Sprite = "vest",
        Desc = "Take your vest off/on",
        Button = 14,
        Name = "Vest"
    },
    ["hair"] = {
        Func = function() ToggleClothing("hair") end,
        Sprite = "hair",
        Desc = "Put your hair up/down/in a bun/ponytail.",
        Button = 7,
        Name = "Hair"
    },
    ["hat"] = {
        Func = function() ToggleProps("Hat") end,
        Sprite = "hat",
        Desc = "Take your hat off/on",
        Button = 4,
        Name = "Hat"
    },
    ["glasses"] = {
        Func = function() ToggleProps("Glasses") end,
        Sprite = "glasses",
        Desc = "Take your glasses off/on",
        Button = 9,
        Name = "Glasses"
    },
    ["ear"] = {
        Func = function() ToggleProps("Ear") end,
        Sprite = "ear",
        Desc = "Take your ear accessory off/on",
        Button = 10,
        Name = "Ear"
    },
    ["neck"] = {
        Func = function() ToggleClothing("Neck") end,
        Sprite = "neck",
        Desc = "Take your neck accessory off/on",
        Button = 11,
        Name = "Neck"
    },
    ["watch"] = {
        Func = function() ToggleProps("Watch") end,
        Sprite = "watch",
        Desc = "Take your watch off/on",
        Button = 12,
        Name = "Watch",
        Rotation = 5.0
    },
    ["bracelet"] = {
        Func = function() ToggleProps("Bracelet") end,
        Sprite = "bracelet",
        Desc = "Take your bracelet off/on",
        Button = 13,
        Name = "Bracelet"
    },
    ["mask"] = {
        Func = function() ToggleClothing("Mask") end,
        Sprite = "mask",
        Desc = "Take your mask off/on",
        Button = 6,
        Name = "Mask"
    }
}

local bags = {[40] = true, [41] = true, [44] = true, [45] = true}

Config.ExtraCommands = {
    ["pants"] = {
        Func = function() ToggleClothing("Pants", true) end,
        Sprite = "pants",
        Desc = "Take your pants off/on",
        Name = "Pants",
        OffsetX = -0.04,
        OffsetY = 0.0
    },
    ["shirt"] = {
        Func = function() ToggleClothing("Shirt", true) end,
        Sprite = "shirt",
        Desc = "Take your shirt off/on",
        Name = "shirt",
        OffsetX = 0.04,
        OffsetY = 0.0
    },
    ["reset"] = {
        Func = function()
            if not ResetClothing(true) then
                Notify('Nothing To Reset', 'error')
            end
        end,
        Sprite = "reset",
        Desc = "Revert everything back to normal",
        Name = "reset",
        OffsetX = 0.12,
        OffsetY = 0.2,
        Rotate = true
    },
    ["bagoff"] = {
        Func = function() ToggleClothing("Bagoff", true) end,
        Sprite = "bagoff",
        SpriteFunc = function()
            local Bag = GetPedDrawableVariation(PlayerPedId(), 5)
            local BagOff = LastEquipped["Bagoff"]
            if LastEquipped["Bagoff"] then
                if bags[BagOff.Drawable] then
                    return "bagoff"
                else
                    return "paraoff"
                end
            end
            if Bag ~= 0 then
                if bags[Bag] then
                    return "bagoff"
                else
                    return "paraoff"
                end
            else
                return false
            end
        end,
        Desc = "Take your bag off/on",
        Name = "bagoff",
        OffsetX = -0.12,
        OffsetY = 0.2
    }
}