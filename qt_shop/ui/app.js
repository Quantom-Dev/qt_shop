let shopItems = [];
let cartItems = [];
let currentCategory = 'all';
let currentPage = 1;
let itemsPerPage = 12;
let totalPages = 1;
let currentSort = 'name-asc';
let currentShop = '';
let currentCurrency = '$';
let categories = {};
let selectedPaymentMethod = 'cash';
let searchQuery = '';
let shopContainer;
let closeButton;
let categoriesList;
let productsList;
let cartItemsContainer;
let cartTotalPrice;
let checkoutButton;
let paymentMethods;
let payWithCash;
let payWithBank;
let notification;
let notificationIcon;
let notificationMessage;
let searchInput;
let sortSelect;
let sortValue;
let shopName;

function initDOMElements() {
    shopContainer = document.getElementById('shop-container');
    closeButton = document.getElementById('close-button');
    categoriesList = document.getElementById('categories-list');
    productsList = document.getElementById('products-list');
    cartItemsContainer = document.getElementById('cart-items');
    cartTotalPrice = document.getElementById('cart-total-price');
    checkoutButton = document.getElementById('checkout-button');
    paymentMethods = document.getElementById('payment-methods');
    payWithCash = document.getElementById('pay-cash');
    payWithBank = document.getElementById('pay-bank');
    notification = document.getElementById('notification');
    notificationIcon = document.getElementById('notification-icon');
    notificationMessage = document.getElementById('notification-message');
    searchInput = document.getElementById('search-input');
    sortSelect = document.getElementById('sort-select');
    sortValue = document.getElementById('sort-value');
    shopName = document.getElementById('shop-name');

    return shopContainer && closeButton && categoriesList && productsList && cartItemsContainer && 
           cartTotalPrice && checkoutButton && paymentMethods && payWithCash && payWithBank && 
           notification && notificationIcon && notificationMessage && searchInput && sortSelect && 
           sortValue && shopName;
}

document.addEventListener('DOMContentLoaded', () => {
    if (!initDOMElements()) {
        console.error('Impossible de trouver tous les éléments requis dans le DOM');
        return;
    }

    shopContainer.style.display = 'none';
    
    window.addEventListener('message', (event) => {
        const data = event.data;
        
        if (data.action === 'openShop') {
            openShop(data);
        } else if (data.action === 'closeShop') {
            closeShop();
        } else if (data.action === 'purchaseResult') {
            handlePurchaseResult(data);
        }
    });
    
    initEventListeners();
});

function initEventListeners() {
    if (!initDOMElements()) {
        console.error('Impossible d\'initialiser les écouteurs d\'événements: éléments DOM manquants');
        return;
    }
    

    closeButton.addEventListener('click', () => {
        sendMessage('close');
    });


    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape' && shopContainer.style.display !== 'none') {
            sendMessage('close');
        }
    });
    

    categoriesList.addEventListener('click', (event) => {
        const categoryItem = event.target.closest('.shop-filter');
        if (categoryItem) {
            const category = categoryItem.dataset.category;
            if (category) {
                filterByCategory(category);
            }
        }
    });
    

    sortSelect.addEventListener('click', () => {
        const options = document.querySelector('.options');
        if (options && options.style) {
            if (options.style.display === 'none') {
                options.style.display = 'block';
            } else {
                options.style.display = 'none';
            }
        }
    });
    
    const optionElements = document.querySelectorAll('.option');
    if (optionElements && optionElements.length > 0) {
        optionElements.forEach(option => {
            option.addEventListener('click', () => {
                currentSort = option.dataset.sort;
                sortValue.textContent = option.textContent;
                const options = document.querySelector('.options');
                if (options && options.style) {
                    options.style.display = 'none';
                }
                renderProducts();
            });
        });
    } else {
        console.warn('Éléments d\'options de tri non trouvés');
    }
    
    searchInput.addEventListener('input', () => {
        searchQuery = searchInput.value.toLowerCase();
        renderProducts();
    });
    
    productsList.addEventListener('click', (event) => {
        const product = event.target.closest('.shopcard-container');
        if (product) {
            const itemName = product.dataset.item;
            const item = shopItems.find(item => item.name === itemName);
            if (item) {
                addToCart(item, 1);
            }
        }
    });
    
    cartItemsContainer.addEventListener('click', (event) => {
        const removeButton = event.target.closest('.basket-remove-btn');
        if (removeButton) {
            const itemIndex = parseInt(removeButton.closest('.basket-container').dataset.index);
            removeFromCart(itemIndex);
        }
        
        const decreaseButton = event.target.closest('.basket-quantity-btn.decrease');
        if (decreaseButton) {
            const itemIndex = parseInt(decreaseButton.closest('.basket-container').dataset.index);
            decreaseCartItemQuantity(itemIndex);
        }
        
        const increaseButton = event.target.closest('.basket-quantity-btn.increase');
        if (increaseButton) {
            const itemIndex = parseInt(increaseButton.closest('.basket-container').dataset.index);
            increaseCartItemQuantity(itemIndex);
        }
    });
    
    checkoutButton.addEventListener('click', () => {
        if (cartItems.length === 0) {
            showNotification('Votre panier est vide', 'error');
            return;
        }
        togglePaymentMethods(true);
    });
    
    payWithCash.addEventListener('click', () => {
        payWithMethod('cash');
    });
    
    payWithBank.addEventListener('click', () => {
        payWithMethod('bank');
    });
}

function openShop(data) {
    if (!initDOMElements()) {
        console.error('Impossible d\'ouvrir le shop: éléments DOM manquants');
        return;
    }
    
    shopContainer.style.display = 'flex';
    shopItems = data.items || [];
    currentShop = data.shopName || 'MAGASIN';
    currentCurrency = data.currency || '$';
    categories = data.categories || {};
    itemsPerPage = data.maxItems || 12;
    
    shopName.textContent = currentShop;
    
    renderCategories();
    
    renderProducts();

    clearCart();
    
    togglePaymentMethods(false);
}


function closeShop() {
    if (!initDOMElements()) {
        console.error('Impossible de fermer le shop: éléments DOM manquants');
        return;
    }
    
    shopContainer.style.display = 'none';
    
    shopItems = [];
    cartItems = [];
    currentCategory = 'all';
    currentPage = 1;
    currentSort = 'name-asc';
    searchQuery = '';
    
    categoriesList.innerHTML = '<div class="shop-filter selected" data-category="all">Tout</div>';
    productsList.innerHTML = '';
    cartItemsContainer.innerHTML = '<div class="cart-empty">Votre panier est vide</div>';
    cartTotalPrice.textContent = `0${currentCurrency}`;
    searchInput.value = '';
    sortValue.textContent = 'Prix';
}

function togglePaymentMethods(show) {
    if (paymentMethods) {
        paymentMethods.style.display = show ? 'flex' : 'none';
    }
}

function renderCategories() {
    if (!categoriesList) return;
    
    categoriesList.innerHTML = '<div class="shop-filter selected" data-category="all">Tout</div>';
    
    const uniqueCategories = {};
    shopItems.forEach(item => {
        if (item.category) {
            uniqueCategories[item.category] = true;
        }
    });
    
    for (const category in uniqueCategories) {
        if (categories[category]) {
            const filter = document.createElement('div');
            filter.classList.add('shop-filter');
            filter.dataset.category = category;
            filter.textContent = categories[category].label || category;
            categoriesList.appendChild(filter);
        }
    }
}

function filterByCategory(category) {
    currentCategory = category;
    
    const filters = document.querySelectorAll('.shop-filter');
    filters.forEach(filter => {
        if (filter.dataset.category === category) {
            filter.classList.add('selected');
        } else {
            filter.classList.remove('selected');
        }
    });
    
    renderProducts();
}

function renderProducts() {
    if (!productsList) return;
    
    let filteredItems = shopItems;
    
    if (currentCategory !== 'all') {
        filteredItems = filteredItems.filter(item => item.category === currentCategory);
    }
    
    if (searchQuery) {
        filteredItems = filteredItems.filter(item => 
            item.label.toLowerCase().includes(searchQuery) || 
            (item.description && item.description.toLowerCase().includes(searchQuery))
        );
    }
    
    switch (currentSort) {
        case 'name-asc':
            filteredItems.sort((a, b) => a.label.localeCompare(b.label));
            break;
        case 'name-desc':
            filteredItems.sort((a, b) => b.label.localeCompare(a.label));
            break;
        case 'price-asc':
            filteredItems.sort((a, b) => a.price - b.price);
            break;
        case 'price-desc':
            filteredItems.sort((a, b) => b.price - a.price);
            break;
    }
    
    productsList.innerHTML = '';
    
    if (filteredItems.length === 0) {
        const noItems = document.createElement('div');
        noItems.classList.add('no-items');
        noItems.textContent = 'Aucun produit trouvé';
        productsList.appendChild(noItems);
        return;
    }
    
    filteredItems.forEach(item => {
        const card = document.createElement('div');
        card.classList.add('shopcard-container');
        card.dataset.item = item.name;
        
        const header = document.createElement('div');
        header.classList.add('shopcard-header');
        header.textContent = `${item.price}${currentCurrency}`;
        
        const img = document.createElement('img');
        img.src = `nui://ox_inventory/web/images/${item.name}.png`;
        img.alt = item.label;
        img.onerror = function() {
            this.src = 'nui://qt_shop/ui/assets/default.png';
        };
        
        const footer = document.createElement('div');
        footer.classList.add('shopcard-footer');
        footer.textContent = item.label;
        
        card.appendChild(header);
        card.appendChild(img);
        card.appendChild(footer);
        
        productsList.appendChild(card);
    });
}

function addToCart(item, quantity) {

    const existingItemIndex = cartItems.findIndex(cartItem => cartItem.name === item.name);
    
    if (existingItemIndex !== -1) {

        cartItems[existingItemIndex].quantity += quantity;
    } else {

        cartItems.push({
            name: item.name,
            label: item.label,
            price: item.price,
            quantity: quantity,
            image: item.image
        });
    }
    
    renderCart();
    
    showNotification(`${quantity}x ${item.label} ajouté au panier`, 'success');
}

function removeFromCart(index) {
    if (index >= 0 && index < cartItems.length) {
        const item = cartItems[index];
        cartItems.splice(index, 1);
        
        renderCart();
        
        showNotification(`${item.label} retiré du panier`, 'warning');
    }
}

function decreaseCartItemQuantity(index) {
    if (index >= 0 && index < cartItems.length) {
        if (cartItems[index].quantity > 1) {
            cartItems[index].quantity--;
            renderCart();
        } else {
            removeFromCart(index);
        }
    }
}

function increaseCartItemQuantity(index) {
    if (index >= 0 && index < cartItems.length) {
        cartItems[index].quantity++;
        renderCart();
    }
}

function clearCart() {
    cartItems = [];
    renderCart();
}

function renderCart() {
    if (!cartItemsContainer || !cartTotalPrice) return;
    
    cartItemsContainer.innerHTML = '';
    
    let totalPrice = 0;
    cartItems.forEach(item => {
        totalPrice += item.price * item.quantity;
    });
    
    cartTotalPrice.textContent = `${totalPrice}${currentCurrency}`;
    
    if (cartItems.length === 0) {
        const emptyCart = document.createElement('div');
        emptyCart.classList.add('cart-empty');
        emptyCart.textContent = 'Votre panier est vide';
        cartItemsContainer.appendChild(emptyCart);
        return;
    }
    
    cartItems.forEach((item, index) => {
        const basketContainer = document.createElement('div');
        basketContainer.classList.add('basket-container');
        basketContainer.dataset.index = index;
        
        const basketTitle = document.createElement('div');
        basketTitle.classList.add('basket-title');
        
        const img = document.createElement('img');
        img.src = `nui://ox_inventory/web/images/${item.name}.png`;
        img.alt = item.label;
        img.onerror = function() {
            this.src = 'nui://qt_shop/ui/assets/default.png';
        };
        
        const basketName = document.createElement('div');
        basketName.classList.add('basket-name');
        basketName.textContent = item.label;
        
        basketTitle.appendChild(img);
        basketTitle.appendChild(basketName);
        
        const basketDetails = document.createElement('div');
        basketDetails.classList.add('basket-details');
        
        const basketQuantity = document.createElement('div');
        basketQuantity.classList.add('basket-quantity');
        
        const decreaseBtn = document.createElement('button');
        decreaseBtn.classList.add('basket-quantity-btn', 'decrease');
        decreaseBtn.textContent = '-';
        
        const quantitySpan = document.createElement('span');
        quantitySpan.textContent = item.quantity;
        
        const increaseBtn = document.createElement('button');
        increaseBtn.classList.add('basket-quantity-btn', 'increase');
        increaseBtn.textContent = '+';
        
        basketQuantity.appendChild(decreaseBtn);
        basketQuantity.appendChild(quantitySpan);
        basketQuantity.appendChild(increaseBtn);
        
        const basketPrice = document.createElement('div');
        basketPrice.classList.add('basket-price');
        basketPrice.textContent = `${item.price * item.quantity}${currentCurrency}`;
        
        const basketRemoveBtn = document.createElement('button');
        basketRemoveBtn.classList.add('basket-remove-btn');
        basketRemoveBtn.innerHTML = '<i class="fas fa-times"></i>';
        
        basketDetails.appendChild(basketQuantity);
        basketDetails.appendChild(basketPrice);
        basketDetails.appendChild(basketRemoveBtn);
        
        basketContainer.appendChild(basketTitle);
        basketContainer.appendChild(basketDetails);
        
        cartItemsContainer.appendChild(basketContainer);
    });
}

function payWithMethod(method) {
    if (cartItems.length === 0) {
        showNotification('Votre panier est vide', 'error');
        return;
    }
    
    sendMessage('payWithMethod', { 
        items: cartItems,
        method: method
    });
    
    togglePaymentMethods(false);
}

function showNotification(message, type = 'info') {
    if (!notification || !notificationIcon || !notificationMessage) return;
    
    notification.className = '';
    notification.classList.add(type);
    
    switch (type) {
        case 'success':
            notificationIcon.className = 'fas fa-check-circle';
            break;
        case 'error':
            notificationIcon.className = 'fas fa-times-circle';
            break;
        case 'warning':
            notificationIcon.className = 'fas fa-exclamation-circle';
            break;
        default:
            notificationIcon.className = 'fas fa-info-circle';
            break;
    }
    
    notificationMessage.textContent = message;
    
    notification.classList.add('show');
    
    setTimeout(() => {
        notification.classList.remove('show');
        notification.classList.add('hidden');
    }, 3000);
}

function handlePurchaseResult(data) {
    if (data.success) {
        clearCart();
        
        showNotification(data.message, 'success');
        
        sendMessage('playAnimation', {
            dict: 'mp_common',
            anim: 'givetake1_a',
            duration: 2500
        });
    } else {
        showNotification(data.message, 'error');
    }
}

function sendMessage(action, data = {}) {
    fetch(`https://${GetParentResourceName()}/${action}`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify(data)
    }).then(resp => resp.json()).then(resp => {
        if (action === 'canPurchaseItems' && resp) {
            if (!resp.canPurchase) {
                showNotification(resp.message, 'error');
                togglePaymentMethods(false);
            }
        }
    }).catch(error => {
        console.error('Error:', error);
    });
}