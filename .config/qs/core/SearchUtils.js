function filterByFields(items, query, fieldsOrExtractor) {
    if (!items || !items.length) return [];
    const q = String(query || "").trim().toLowerCase();
    if (!q) return items;

    const useFn = typeof fieldsOrExtractor === "function";
    return items.filter(item => {
        if (!item) return false;
        const values = useFn
            ? fieldsOrExtractor(item)
            : fieldsOrExtractor.map(key => item[key]);
        if (!values) return false;
        for (let i = 0; i < values.length; i++) {
            const val = values[i];
            if (val !== undefined && val !== null && String(val).toLowerCase().includes(q)) {
                return true;
            }
        }
        return false;
    });
}
