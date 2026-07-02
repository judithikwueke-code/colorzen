"""Bootstrap catalog source list. `query` is the Pixabay search term (kept
short — illustrations/vectors search better with simple keywords); `prompt`
is kept for a future AI-generation path. Original content only, not derived
from any reference app."""

STYLE_SUFFIX = (
    ", simple flat illustration, vector art style, bold clean shapes, "
    "minimal detail, plain solid background, no gradients, no text"
)

PROMPTS = [
    # Animals
    {"slug": "fox", "category": "animals", "difficulty": "easy", "title": "Fox", "query": "fox cartoon", "prompt": "a friendly fox sitting"},
    {"slug": "owl", "category": "animals", "difficulty": "easy", "title": "Owl", "query": "owl cartoon", "prompt": "a wise owl perched on a branch"},
    {"slug": "elephant", "category": "animals", "difficulty": "medium", "title": "Elephant", "query": "elephant cartoon", "prompt": "an elephant walking"},
    {"slug": "cat", "category": "animals", "difficulty": "easy", "title": "Cat", "query": "cat cartoon", "prompt": "a cute cat sitting"},
    {"slug": "butterfly", "category": "animals", "difficulty": "medium", "title": "Butterfly", "query": "butterfly illustration", "prompt": "a butterfly with patterned wings"},
    {"slug": "whale", "category": "animals", "difficulty": "easy", "title": "Whale", "query": "whale cartoon", "prompt": "a whale swimming"},
    {"slug": "rabbit", "category": "animals", "difficulty": "easy", "title": "Rabbit", "query": "rabbit cartoon", "prompt": "a rabbit sitting in grass"},
    {"slug": "peacock", "category": "animals", "difficulty": "hard", "title": "Peacock", "query": "peacock illustration", "prompt": "a peacock with its tail feathers spread"},

    # Nature
    {"slug": "mountain_lake", "category": "nature", "difficulty": "easy", "title": "Mountain Lake", "query": "mountain lake illustration", "prompt": "a mountain landscape with a lake"},
    {"slug": "tree", "category": "nature", "difficulty": "easy", "title": "Tree", "query": "tree illustration", "prompt": "a large tree on a hill"},
    {"slug": "sunflower", "category": "nature", "difficulty": "medium", "title": "Sunflower", "query": "sunflower illustration", "prompt": "a sunflower in a pot"},
    {"slug": "cactus", "category": "nature", "difficulty": "easy", "title": "Cactus", "query": "cactus illustration", "prompt": "a cactus in a pot"},
    {"slug": "beach", "category": "nature", "difficulty": "easy", "title": "Beach", "query": "beach illustration", "prompt": "a beach with palm trees"},
    {"slug": "forest", "category": "nature", "difficulty": "medium", "title": "Forest", "query": "forest illustration", "prompt": "a forest path with trees"},

    # Patterns / mandalas
    {"slug": "mandala_1", "category": "patterns", "difficulty": "hard", "title": "Mandala", "query": "mandala", "prompt": "a circular mandala pattern"},
    {"slug": "geometric_1", "category": "patterns", "difficulty": "medium", "title": "Geometric Pattern", "query": "geometric pattern", "prompt": "a geometric pattern of overlapping shapes"},
    {"slug": "mandala_2", "category": "patterns", "difficulty": "expert", "title": "Floral Mandala", "query": "floral mandala", "prompt": "an ornate floral mandala pattern"},
    {"slug": "stars_pattern", "category": "patterns", "difficulty": "easy", "title": "Stars", "query": "stars pattern cartoon", "prompt": "a pattern of stars and moons"},

    # Landmarks
    {"slug": "lighthouse", "category": "landmarks", "difficulty": "medium", "title": "Lighthouse", "query": "lighthouse illustration", "prompt": "a lighthouse on a cliff by the sea"},
    {"slug": "castle", "category": "landmarks", "difficulty": "medium", "title": "Castle", "query": "castle illustration", "prompt": "a fairytale castle"},
    {"slug": "windmill", "category": "landmarks", "difficulty": "easy", "title": "Windmill", "query": "windmill illustration", "prompt": "a windmill in a field"},
    {"slug": "bridge", "category": "landmarks", "difficulty": "medium", "title": "Bridge", "query": "bridge illustration", "prompt": "an arched bridge over a river"},

    # Fantasy
    {"slug": "dragon", "category": "fantasy", "difficulty": "hard", "title": "Dragon", "query": "dragon cartoon", "prompt": "a friendly cartoon dragon"},
    {"slug": "unicorn", "category": "fantasy", "difficulty": "medium", "title": "Unicorn", "query": "unicorn illustration", "prompt": "a unicorn standing in a meadow"},
    {"slug": "mermaid", "category": "fantasy", "difficulty": "medium", "title": "Mermaid", "query": "mermaid illustration", "prompt": "a mermaid sitting on a rock"},
    {"slug": "wizard_hat", "category": "fantasy", "difficulty": "easy", "title": "Wizard Hat", "query": "wizard hat illustration", "prompt": "a wizard's hat and a spellbook"},

    # Everyday objects
    {"slug": "coffee_cup", "category": "objects", "difficulty": "easy", "title": "Coffee Cup", "query": "coffee cup illustration", "prompt": "a cup of coffee on a saucer"},
    {"slug": "bicycle", "category": "objects", "difficulty": "medium", "title": "Bicycle", "query": "bicycle illustration", "prompt": "a bicycle with a basket of flowers"},
    {"slug": "hot_air_balloon", "category": "objects", "difficulty": "medium", "title": "Hot Air Balloon", "query": "hot air balloon illustration", "prompt": "a hot air balloon in the sky"},
    {"slug": "umbrella", "category": "objects", "difficulty": "easy", "title": "Umbrella", "query": "umbrella illustration", "prompt": "an open umbrella in the rain"},
]


def full_prompt(entry: dict) -> str:
    return entry["prompt"] + STYLE_SUFFIX
