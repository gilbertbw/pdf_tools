defprotocol FDF.Encoder do
  @type t :: term

  @spec encode(t) :: list()
  def encode(value)
end
