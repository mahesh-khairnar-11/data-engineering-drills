"""Functions to help play and score a game of blackjack.
"""
FACE_CARDS = {'J','K','Q'} # well, no you for following function untill new function demands 
NUMBERED_CARD =  {'2','3','4','5','6','7','8','9','10'}  # well, no you for following function untill new function demands 
TEN_CARDS = {'10','J','K','Q'}

def value_of_card(card):
    """Determine the scoring value of a card.

    Parameters:
        card (str): The given card.

    Returns:
        int: The value of a given card.  See below for values.

        1.  'J', 'Q', or 'K' (otherwise known as "face cards") = 10
        2.  'A' (ace card) = 1
        3.  '2' - '10' = numerical value.
    """
    if card in FACE_CARDS:
        return 10
    if card == 'A' :
        return 1 
    return int(card)
    
    


def higher_card(card_one, card_two):
    """Determine which card has a higher value in the hand.

    Parameters:
        card_one (str): First card dealt in the hand.  See below for values.
        card_two (str): Second card dealt in the hand. See below for values.

        1.  'J', 'Q', or 'K' (otherwise known as "face cards") = 10
        2.  'A' (ace card) = 1
        3.  '2' - '10' = numerical value.

    Returns:
        str or tuple: The resulting tuple contains both cards if they are of equal value.
    """
    card_1 = value_of_card(card_one)
    card_2 = value_of_card(card_two)
    if card_1 > card_2 :
        return card_one
    if card_2 > card_1 :
        return card_two 
    return (card_one,card_two)


def value_of_ace(card_one, card_two):
    """Calculate the most advantageous value for an upcoming ace card.

    Parameters:
        card_one (str): First card dealt in the hand.  See below for values.
        card_two (str): Second card dealt in the hand. See below for values.

        1.  'J', 'Q', or 'K' (otherwise known as "face cards") = 10
        2.  'A' (ace card) = 11 (if already in hand)
        3.  '2' - '10' = numerical value.

    Returns:
        int: Either 1 or 11, which is the value of the upcoming ace card.
    """
    sum_of_cards = value_of_card(card_one) + value_of_card(card_two)
    if sum_of_cards <= 10 and (card_one != 'A' and card_two != 'A'):
        return 11
    return 1


def is_blackjack(card_one, card_two):
    """Determine if the hand is a 'natural' or 'blackjack'.

    Parameters:
        card_one (str): First card dealt in the hand.  See below for values.
        card_two (str): Second card dealt in the hand. See below for values.

        1.  'J', 'Q', or 'K' (otherwise known as "face cards") = 10
        2.  'A' (ace card) = 11 (if already in hand)
        3.  '2' - '10' = numerical value.

    Returns:
        bool: Is the hand is a blackjack (two cards worth 21).
    """
    pair_of_cards = (card_one, card_two)
    return 'A' in pair_of_cards and (card_one in TEN_CARDS or card_two in TEN_CARDS)

def can_split_pairs(card_one, card_two):
    """Determine if a player can split their hand into two hands.

    Parameters:
        card_one (str): First card in the hand.
        card_two (str): Second card in the hand.

   Returns:
        bool: Can the hand be split into two pairs? (i.e. cards are of the same value).
    """
    return  value_of_card(card_one) == value_of_card(card_two)



def can_double_down(card_one, card_two):
    """Determine if a blackjack player can place a double down bet.

    Parameters:
        card_one (str): First card in the hand.
        card_two (str): Second card in the hand.

    Returns:
        bool: Can the hand can be doubled down? (i.e. totals 9, 10 or 11 points).
    """
    sum_of_cards = value_of_card(card_one) + value_of_card(card_two)
    return sum_of_cards in (9,10,11)
