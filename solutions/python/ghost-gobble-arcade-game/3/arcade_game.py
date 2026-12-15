"""Functions for implementing the rules of the classic arcade game Pac-Man."""


def eat_ghost(power_pellet_active, touching_ghost):
    """Verify that Pac-Man can eat a ghost if he is empowered by a power pellet."""
    return power_pellet_active and touching_ghost


def score(touching_power_pellet, touching_dot):
    """Verify that Pac-Man has scored when a power pellet or dot has been eaten."""
    return touching_power_pellet or touching_dot


def lose(power_pellet_active, touching_ghost):
    """Trigger GAME OVER when Pac-Man touches a ghost without a power pellet."""
    return not power_pellet_active and touching_ghost


def win(has_eaten_all_dots, power_pellet_active, touching_ghost):
    """Trigger victory when all dots are eaten and Pac-Man has not lost."""
    return has_eaten_all_dots and not lose(power_pellet_active, touching_ghost)