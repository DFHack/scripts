locate-ore
==========

.. dfhack-tool::
    :summary: Scan the map for ore and other mineral veins.
    :tags: fort armok productivity map

This tool finds and designates for digging one tile of a specific metal ore or
other vein mineral, such as coal or a gem. If you want to dig **all** tiles of
that kind of ore, highlight that tile with the keyboard cursor and run
`digtype <dig>`.

Only veins and clusters are searched, not layer stone, so a flux stone like
marble that forms whole layers is not found.

By default, the tool only searches ore veins that your dwarves have discovered.

Note that looking for a particular metal might find an ore that contains that
metal along with other metals. For example, locating silver may find
tetrahedrite, which contains silver and copper.

Usage
-----

``locate-ore [list] [<options>]``
    List metal ores available on the map, or all vein minerals with ``--minerals``.
``locate-ore <type> [<options>]``
    Finds a tile of the specified ore, metal, or mineral, zooms the screen so
    that tile is visible, and designates that tile for digging.

Options
-------

``-a``, ``--all``
    Also search undiscovered ore veins.
``-m``, ``--minerals``
    List all vein minerals, not only metal ores.

Examples
--------

``locate-ore``
    List discovered metal ores.

::

    locate-ore hematite
    locate-ore iron
    locate-ore silver --all
    locate-ore coal_bituminous
    locate-ore list --minerals
