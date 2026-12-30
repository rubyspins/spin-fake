# frozen_string_literal: true
# strict: true

module SpinFake
  # Compact compiled-in frozen wordlists (no runtime YAML or filesystem reads).
  module Data
    FIRST_NAMES = %w[
      Ada Akiko Alice Amina Arthur Ben Clara Daniel Elena Elias Emma Farid
      Grace Hannah Haruto Hugo Ingrid Iris Jack Jonas Julia Kaito Kenji Lara
      Leo Liam Lin Lucas Maya Mei Mina Nadia Noah Nora Omar Oscar
      Priya Ren Rosa Sam Sara Sofia Sora Theo Tomas Yoko Yuki Zara
    ].freeze

    LAST_NAMES = %w[
      Aoki Bennett Brooks Carter Chen Clark Costa Diaz Evans Fischer Fujita Garcia
      Green Hall Hansen Hayashi Ito Jensen Kato Kim Klein Kobayashi Laurent Lee
      Lind Lopez Martin Meyer Mori Nakamura Nguyen Novak Okafor Park Patel Perez
      Reed Rivera Rossi Sato Schmidt Silva Suzuki Takahashi Tanaka Torres Weber Yamada
    ].freeze

    ADJECTIVES = %w[
      amber brisk bright calm cedar clear cobalt crisp deep early ember fair
      gentle golden green hollow ivory keen light lucid mellow misty narrow northern
      pale quiet rapid rosy sharp silent silver simple slow smooth soft solar
      steady still stone swift tender true warm wide wild winter wooden young
    ].freeze

    NOUNS = %w[
      anchor bridge brook canyon cedar cliff cloud compass copper creek harbor hearth
      hill island lantern leaf lighthouse meadow mesa mist moon orchard pebble pine
      plain pond quartz ridge river road rock sail shore signal slate spark
      spring star stone stream summit tide timber trail valley village wave wind
    ].freeze

    VERBS = %w[
      builds carries crosses drifts echoes fades follows gathers glides glows grows guides
      holds keeps leads lifts lights lingers moves opens passes reaches rests rises
      rolls runs sails settles shines shifts sings sleeps sparks stays turns wanders
    ].freeze

    PREPOSITIONS = %w[
      across along around beside beyond by near over past through toward under
    ].freeze

    # RFC 2606 reserved test domains so generated emails/URLs never address real hosts.
    DOMAINS = %w[example.com example.org example.test].freeze

    URL_SECTIONS = %w[articles docs guides items notes posts projects stories topics].freeze

    # RFC 5737 documentation/test IPv4 prefixes.
    IPV4_PREFIXES = %w[192.0.2 198.51.100 203.0.113].freeze

    HEX_CHARS = "0123456789abcdef"
    ALNUM_CHARS = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
  end
end
