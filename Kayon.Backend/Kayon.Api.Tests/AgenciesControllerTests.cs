using Xunit;
using Moq;
using Kayon.Api.Controllers;
using Kayon.Api.Services;
using Kayon.Api.Models;
using Kayon.Api.Configurations;
using Microsoft.AspNetCore.Mvc;
using System.Collections.Generic;
using System.Threading.Tasks;
using System.Security.Claims;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Options;
using Microsoft.Extensions.Logging;
using System.IO;
using System.Threading;

#nullable enable

namespace Kayon.Api.Tests
{
    public class AgenciesControllerTests
    {
        private readonly Mock<IAgencyService> _mockAgencyService;
        private readonly Mock<IUserService> _mockUserService;
        private readonly Mock<IUserAgencyService> _mockUserAgencyService;
        private readonly Mock<IAgencyOnboardingService> _mockAgencyOnboardingService;
        private readonly Mock<IFileStorage> _mockFileStorage;
        private readonly Mock<IOptions<StorageSettings>> _mockStorageOptions;
        private readonly Mock<ILogger<AgenciesController>> _mockLogger;
        private readonly AgenciesController _controller;

        public AgenciesControllerTests()
        {
            _mockAgencyService = new Mock<IAgencyService>();
            _mockUserService = new Mock<IUserService>();
            _mockUserAgencyService = new Mock<IUserAgencyService>();
            _mockAgencyOnboardingService = new Mock<IAgencyOnboardingService>();
            _mockFileStorage = new Mock<IFileStorage>();
            _mockStorageOptions = new Mock<IOptions<StorageSettings>>();
            _mockLogger = new Mock<ILogger<AgenciesController>>();

            _mockStorageOptions
                .Setup(x => x.Value)
                .Returns(new StorageSettings());

            _controller = new AgenciesController(
                _mockAgencyService.Object,
                _mockUserService.Object,
                _mockUserAgencyService.Object,
                _mockAgencyOnboardingService.Object,
                _mockFileStorage.Object,
                _mockStorageOptions.Object,
                _mockLogger.Object);
        }

        #region GetAll Tests

        [Fact]
        public async Task GetAll_WithoutPagination_ReturnsAllAgencies()
        {
            // Arrange
            var agencies = new List<Agency>
            {
                new Agency { Id = "1", LegalName = "Agency 1", Phone = "123", Email = "a@a.com", Address = new Address() },
                new Agency { Id = "2", LegalName = "Agency 2", Phone = "456", Email = "b@b.com", Address = new Address() }
            };
            _mockAgencyService.Setup(s => s.GetAllAsync()).ReturnsAsync(agencies);

            // Act
            var result = await _controller.GetAll(1, 20, null);

            // Assert
            var okResult = Assert.IsType<OkObjectResult>(result);
            var returnedAgencies = Assert.IsAssignableFrom<IEnumerable<Agency>>(okResult.Value);
            Assert.Equal(2, ((List<Agency>)returnedAgencies).Count);
        }

        [Fact]
        public async Task GetAll_WithPagination_ReturnsPagedResult()
        {
            // Arrange
            var pagedResult = new PagedResult<Agency>
            {
                Items = new List<Agency> { new Agency { Id = "1", LegalName = "Agency 1", Phone = "123", Email = "a@a.com", Address = new Address() } },
                TotalCount = 10,
                Page = 1,
                PageSize = 5
            };
            _mockAgencyService.Setup(s => s.GetPagedAsync(1, 5, null)).ReturnsAsync(pagedResult);

            // Act
            var result = await _controller.GetAll(1, 5, null);

            // Assert
            var okResult = Assert.IsType<OkObjectResult>(result);
            var returnedResult = Assert.IsType<PagedResult<Agency>>(okResult.Value);
            Assert.Equal(10, returnedResult.TotalCount);
        }

        [Fact]
        public async Task GetAll_WithSearch_ReturnsFilteredAgencies()
        {
            // Arrange
            var pagedResult = new PagedResult<Agency>
            {
                Items = new List<Agency> { new Agency { Id = "1", LegalName = "Test Agency", Phone = "123", Email = "a@a.com", Address = new Address() } },
                TotalCount = 1,
                Page = 1,
                PageSize = 20
            };
            _mockAgencyService.Setup(s => s.GetPagedAsync(1, 20, "Test")).ReturnsAsync(pagedResult);

            // Act
            var result = await _controller.GetAll(1, 20, "Test");

            // Assert
            var okResult = Assert.IsType<OkObjectResult>(result);
            var returnedResult = Assert.IsType<PagedResult<Agency>>(okResult.Value);
            Assert.Single(returnedResult.Items);
        }

        #endregion

        #region GetById Tests

        [Fact]
        public async Task GetById_ExistingId_ReturnsAgency()
        {
            // Arrange
            var agency = new Agency { Id = "1", LegalName = "Test Agency", Phone = "123", Email = "a@a.com", Address = new Address() };
            _mockAgencyService.Setup(s => s.GetByIdAsync("1")).ReturnsAsync(agency);

            // Act
            var result = await _controller.GetById("1");

            // Assert
            var okResult = Assert.IsType<OkObjectResult>(result.Result);
            var returnedAgency = Assert.IsType<Agency>(okResult.Value);
            Assert.Equal("1", returnedAgency.Id);
        }

        [Fact]
        public async Task GetById_NonExistingId_ReturnsNotFound()
        {
            // Arrange
            _mockAgencyService.Setup(s => s.GetByIdAsync("999")).ReturnsAsync((Agency?)null);

            // Act
            var result = await _controller.GetById("999");

            // Assert
            Assert.IsType<NotFoundResult>(result.Result);
        }

        #endregion

        #region Create Tests

        [Fact]
        public async Task Create_WithValidUser_CreatesAgencyViaOnboarding()
        {
            // Arrange
            var userId = "user123";
            var agency = new Agency { LegalName = "New Agency", Phone = "123", Email = "a@a.com", Address = new Address() };
            var createdAgency = new Agency { Id = "1", LegalName = "New Agency", Phone = "123", Email = "a@a.com", Address = new Address() };

            _mockAgencyOnboardingService
                .Setup(s => s.CreateAgencyWithOnboardingAsync(userId, agency))
                .ReturnsAsync(createdAgency);

            // Simuler un utilisateur authentifié
            var claims = new List<Claim> { new Claim(ClaimTypes.NameIdentifier, userId) };
            var identity = new ClaimsIdentity(claims, "TestAuth");
            var claimsPrincipal = new ClaimsPrincipal(identity);
            _controller.ControllerContext = new ControllerContext
            {
                HttpContext = new DefaultHttpContext { User = claimsPrincipal }
            };

            // Act
            var result = await _controller.Create(agency);

            // Assert
            var createdResult = Assert.IsType<CreatedAtActionResult>(result.Result);
            var returnedAgency = Assert.IsType<Agency>(createdResult.Value);
            Assert.Equal("1", returnedAgency.Id);
            _mockAgencyOnboardingService.Verify(
                s => s.CreateAgencyWithOnboardingAsync(userId, agency),
                Times.Once);
        }

        [Fact]
        public async Task Create_WithoutAuthentication_ReturnsUnauthorized()
        {
            // Arrange
            var agency = new Agency { LegalName = "New Agency", Phone = "123", Email = "a@a.com", Address = new Address() };
            _controller.ControllerContext = new ControllerContext
            {
                HttpContext = new DefaultHttpContext()
            };

            // Act
            var result = await _controller.Create(agency);

            // Assert
            var unauthorizedResult = Assert.IsType<UnauthorizedObjectResult>(result.Result);
            Assert.Equal("Utilisateur non authentifié", unauthorizedResult.Value);
        }

        [Fact]
        public async Task Create_WithNonExistingUser_ReturnsUnauthorized()
        {
            // Arrange
            var userId = "user123";
            var agency = new Agency { LegalName = "New Agency", Phone = "123", Email = "a@a.com", Address = new Address() };
            
            _mockAgencyOnboardingService
                .Setup(s => s.CreateAgencyWithOnboardingAsync(userId, agency))
                .ThrowsAsync(new KeyNotFoundException("User not found"));

            var claims = new List<Claim> { new Claim(ClaimTypes.NameIdentifier, userId) };
            var identity = new ClaimsIdentity(claims, "TestAuth");
            var claimsPrincipal = new ClaimsPrincipal(identity);
            _controller.ControllerContext = new ControllerContext
            {
                HttpContext = new DefaultHttpContext { User = claimsPrincipal }
            };

            // Act
            var result = await _controller.Create(agency);

            // Assert
            var unauthorizedResult = Assert.IsType<UnauthorizedObjectResult>(result.Result);
            Assert.Equal("Utilisateur non trouvé", unauthorizedResult.Value);
        }

        #endregion

        #region Update Tests

        [Fact]
        public async Task Update_ExistingAgency_ReturnsNoContent()
        {
            // Arrange
            var id = "1";
            var agency = new Agency { Id = id, LegalName = "Updated Agency", Phone = "123", Email = "a@a.com", Address = new Address() };
            _mockAgencyService.Setup(s => s.GetByIdAsync(id)).ReturnsAsync(agency);
            _mockAgencyService.Setup(s => s.UpdateAsync(id, agency)).ReturnsAsync(true);

            // Act
            var result = await _controller.Update(id, agency);

            // Assert
            Assert.IsType<NoContentResult>(result);
        }

        [Fact]
        public async Task Update_NonExistingAgency_ReturnsNotFound()
        {
            // Arrange
            var id = "999";
            var agency = new Agency { Id = id, LegalName = "Updated Agency", Phone = "123", Email = "a@a.com", Address = new Address() };
            _mockAgencyService.Setup(s => s.GetByIdAsync(id)).ReturnsAsync((Agency?)null);

            // Act
            var result = await _controller.Update(id, agency);

            // Assert
            Assert.IsType<NotFoundResult>(result);
        }

        [Fact]
        public async Task Update_WithSameData_ShouldReturnNoContent()
        {
            // Arrange - Ce test simule le bug où l'update avec les mêmes données retourne 404
            var id = "1";
            var agency = new Agency { Id = id, LegalName = "Same Agency", Phone = "123", Email = "a@a.com", Address = new Address() };
            _mockAgencyService.Setup(s => s.GetByIdAsync(id)).ReturnsAsync(agency);
            // Le service devrait retourner true même si les données sont identiques
            _mockAgencyService.Setup(s => s.UpdateAsync(id, agency)).ReturnsAsync(true);

            // Act
            var result = await _controller.Update(id, agency);

            // Assert
            Assert.IsType<NoContentResult>(result);
        }

        #endregion

        #region Delete Tests

        [Fact]
        public async Task Delete_ExistingAgency_ReturnsNoContent()
        {
            // Arrange
            var id = "1";
            _mockAgencyService.Setup(s => s.DeleteAsync(id)).ReturnsAsync(true);

            // Act
            var result = await _controller.Delete(id);

            // Assert
            Assert.IsType<NoContentResult>(result);
        }

        [Fact]
        public async Task Delete_NonExistingAgency_ReturnsNotFound()
        {
            // Arrange
            var id = "999";
            _mockAgencyService.Setup(s => s.DeleteAsync(id)).ReturnsAsync(false);

            // Act
            var result = await _controller.Delete(id);

            // Assert
            Assert.IsType<NotFoundResult>(result);
        }

        #endregion
    }
}
