// Стан екрана під час завантаження даних
enum LoadState<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(String)
}
